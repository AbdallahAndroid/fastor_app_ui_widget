// Rename every file and folder under lib/ to snake_case and fix all imports.
//
// Run from the package root (where pubspec.yaml is):
//
//   dart run tool/snake_case_rename.dart              -> dry run, prints the plan only
//   dart run tool/snake_case_rename.dart --apply      -> does the renames + import fixes
//   dart run tool/snake_case_rename.dart --files-only -> keep folder names, rename files only
//
// After --apply it writes tool/snake_case_rename_map.json. Use it to fix the
// imports in any app that depends on this package:
//
//   dart run tool/snake_case_rename.dart --consumer D:\path\to\app            (dry run)
//   dart run tool/snake_case_rename.dart --consumer D:\path\to\app --apply
//
// Uses `git mv` when the project is a git repo (history is kept), and a
// two-step move so case-only renames (Log.dart -> log.dart) work on Windows/macOS.

import 'dart:convert';
import 'dart:io';

final _snakeOk = RegExp(r'^[a-z0-9_]+$');
const _scanDirs = ['lib', 'test', 'example', 'bin', 'integration_test', 'test_driver'];
const _skipDirs = {'.dart_tool', 'build', '.git', '.idea', '.symlinks'};
const _mapFileName = 'snake_case_rename_map.json';

void main(List<String> args) {
  final apply = args.contains('--apply');
  final filesOnly = args.contains('--files-only');
  final consumerIndex = args.indexOf('--consumer');

  if (consumerIndex != -1) {
    if (consumerIndex + 1 >= args.length) {
      _fail('Usage: --consumer <path-to-app>');
    }
    _fixConsumer(args[consumerIndex + 1], apply);
    return;
  }

  final root = Directory.current.path;
  final pubspec = File(_join(root, 'pubspec.yaml'));
  if (!pubspec.existsSync()) _fail('Run this from the package root (pubspec.yaml not found).');
  final pkg = _packageName(pubspec.readAsStringSync());

  final libDir = Directory(_join(root, 'lib'));
  if (!libDir.existsSync()) _fail('lib/ not found.');

  // 1) Plan: old lib-relative path -> new lib-relative path (posix style).
  final allLibFiles = _listFiles(libDir).map((f) => _rel(libDir.path, f.path)).toList()..sort();
  final rename = <String, String>{};
  for (final rel in allLibFiles) {
    rename[rel] = _newRel(rel, filesOnly: filesOnly);
  }

  // 2) Collisions (case-insensitive, because Windows/macOS are).
  final seen = <String, String>{};
  for (final e in rename.entries) {
    final key = e.value.toLowerCase();
    if (seen.containsKey(key)) {
      _fail('Name collision: "${seen[key]}" and "${e.key}" would both become "${e.value}". Rename one by hand first.');
    }
    seen[key] = e.key;
  }

  final moves = Map.fromEntries(rename.entries.where((e) => e.key != e.value));

  // 3) Rewrite imports in every Dart file (+ root markdown docs).
  final filesToScan = <String>[]; // root-relative posix paths
  for (final d in _scanDirs) {
    final dir = Directory(_join(root, d));
    if (!dir.existsSync()) continue;
    for (final f in _listFiles(dir)) {
      if (f.path.endsWith('.dart')) filesToScan.add(_rel(root, f.path));
    }
  }
  for (final f in Directory(root).listSync().whereType<File>()) {
    if (f.path.toLowerCase().endsWith('.md')) filesToScan.add(_rel(root, f.path));
  }
  for (final rel in allLibFiles.where((r) => r.toLowerCase().endsWith('.md'))) {
    filesToScan.add('lib/$rel');
  }

  final newContent = <String, String>{}; // keyed by OLD root-relative path
  var editedFiles = 0, editedUris = 0;
  for (final oldPath in filesToScan.toSet()) {
    final file = File(_join(root, oldPath));
    String text;
    try {
      text = file.readAsStringSync();
    } catch (_) {
      stderr.writeln('  ! could not read $oldPath as UTF-8, skipped');
      continue;
    }
    final newPath = _newRootPath(oldPath, rename);
    var count = 0;
    final updated = _rewrite(text, pkg, oldPath, newPath, rename, isDart: oldPath.endsWith('.dart'), onEdit: () => count++);
    if (updated != text) {
      newContent[oldPath] = updated;
      editedFiles++;
      editedUris += count;
    }
  }

  // 4) Report.
  stdout.writeln('Package: $pkg');
  stdout.writeln('Files to rename/move: ${moves.length}');
  for (final e in moves.entries) {
    stdout.writeln('  lib/${e.key}\n    -> lib/${e.value}');
  }
  stdout.writeln('Files with imports to update: $editedFiles ($editedUris import paths)');

  if (!apply) {
    stdout.writeln('\nDry run only. Nothing changed. Run again with --apply to do it.');
    return;
  }

  // 5) Apply moves (two steps: everything to a temp folder, then to the final name).
  final useGit = _isGitRepo(root);
  stdout.writeln('\nMoving files${useGit ? ' with git mv' : ''}...');
  const tmpName = '__snake_case_tmp__';
  final tmpDir = Directory(_join(root, 'lib/$tmpName'))..createSync(recursive: true);
  final entries = moves.entries.toList();
  for (var i = 0; i < entries.length; i++) {
    _move(root, 'lib/${entries[i].key}', 'lib/$tmpName/$i.tmp', useGit);
  }
  _deleteEmptyDirs(libDir); // so case-only folder renames work on Windows/macOS
  for (var i = 0; i < entries.length; i++) {
    _move(root, 'lib/$tmpName/$i.tmp', 'lib/${entries[i].value}', useGit);
    if ((i + 1) % 50 == 0) stdout.writeln('  ${i + 1}/${entries.length}');
  }
  if (tmpDir.existsSync()) tmpDir.deleteSync(recursive: true);

  // 6) Write updated contents at their new location.
  for (final e in newContent.entries) {
    final target = _newRootPath(e.key, rename);
    File(_join(root, target)).writeAsStringSync(e.value);
  }

  // 7) Remove folders left empty under lib/.
  _deleteEmptyDirs(libDir);

  // 8) Save the map for consumer apps.
  final toolDir = Directory(_join(root, 'tool'))..createSync(recursive: true);
  File(_join(toolDir.path, _mapFileName)).writeAsStringSync(
    const JsonEncoder.withIndent('  ').convert({'package': pkg, 'renames': moves}),
  );

  stdout.writeln('\nDone. ${moves.length} files moved, $editedFiles files updated.');
  stdout.writeln('Next: flutter pub get && dart analyze');
}

// ---------------------------------------------------------------- consumer mode

void _fixConsumer(String appPath, bool apply) {
  final scriptDir = File.fromUri(Platform.script).parent.path;
  final mapFile = File(_join(scriptDir, _mapFileName));
  if (!mapFile.existsSync()) _fail('$_mapFileName not found next to this script. Run --apply on the package first.');
  final data = jsonDecode(mapFile.readAsStringSync()) as Map<String, dynamic>;
  final pkg = data['package'] as String;
  final renames = (data['renames'] as Map).cast<String, String>();
  final rename = {...renames};

  final app = Directory(appPath);
  if (!app.existsSync()) _fail('Folder not found: $appPath');
  var edited = 0, uris = 0;
  for (final d in _scanDirs) {
    final dir = Directory(_join(app.path, d));
    if (!dir.existsSync()) continue;
    for (final f in _listFiles(dir).where((f) => f.path.endsWith('.dart'))) {
      final text = f.readAsStringSync();
      var count = 0;
      final updated = _rewritePackageUris(text, pkg, rename, () => count++);
      if (updated != text) {
        edited++;
        uris += count;
        stdout.writeln('  ${_rel(app.path, f.path)} ($count)');
        if (apply) f.writeAsStringSync(updated);
      }
    }
  }
  stdout.writeln('${apply ? 'Updated' : 'Would update'} $edited files ($uris import paths) in $appPath');
  if (!apply) stdout.writeln('Dry run only. Add --apply to write the changes.');
}

// ---------------------------------------------------------------- rewriting

String _rewrite(
  String text,
  String pkg,
  String oldPath,
  String newPath,
  Map<String, String> rename, {
  required bool isDart,
  required void Function() onEdit,
}) {
  var out = _rewritePackageUris(text, pkg, rename, onEdit);
  if (!isDart) return out;

  // Relative imports/exports/parts: 'foo/Bar.dart', '../x/Y.dart'
  final oldDir = _dirname(oldPath);
  final newDir = _dirname(newPath);
  out = out.replaceAllMapped(RegExp(r'''(['"])([^'"\s:$]+\.dart)\1'''), (m) {
    final uri = m[2]!;
    final target = _normalize('$oldDir/$uri');
    if (target == null || !target.startsWith('lib/')) return m[0]!;
    final libRel = target.substring(4);
    final newTarget = rename[libRel];
    if (newTarget == null) return m[0]!;
    final newUri = _relative(newDir, 'lib/$newTarget');
    if (newUri == uri) return m[0]!;
    onEdit();
    return '${m[1]}$newUri${m[1]}';
  });
  return out;
}

String _rewritePackageUris(String text, String pkg, Map<String, String> rename, void Function() onEdit) {
  final re = RegExp('package:${RegExp.escape(pkg)}/([A-Za-z0-9_./\\-]+?\\.dart)');
  return text.replaceAllMapped(re, (m) {
    final rel = m[1]!;
    final newRel = rename[rel];
    if (newRel == null || newRel == rel) return m[0]!;
    onEdit();
    return 'package:$pkg/$newRel';
  });
}

// ---------------------------------------------------------------- naming

String toSnake(String name) {
  if (_snakeOk.hasMatch(name)) return name;
  var r = name.replaceAllMapped(RegExp(r'([A-Z]+)([A-Z][a-z])'), (m) => '${m[1]}_${m[2]}');
  r = r.replaceAllMapped(RegExp(r'([a-z0-9])([A-Z])'), (m) => '${m[1]}_${m[2]}');
  r = r.replaceAllMapped(RegExp(r'([A-Za-z])([0-9])'), (m) => '${m[1]}_${m[2]}');
  r = r.replaceAll(RegExp(r'[\s\-]+'), '_').toLowerCase();
  return r.replaceAll(RegExp(r'_+'), '_');
}

String _newRel(String rel, {required bool filesOnly}) {
  final parts = rel.split('/');
  final out = <String>[];
  for (var i = 0; i < parts.length; i++) {
    final p = parts[i];
    final isLast = i == parts.length - 1;
    if (isLast) {
      if (!p.endsWith('.dart')) {
        out.add(p); // keep README.md etc. as they are
      } else {
        final dot = p.indexOf('.'); // keeps .g.dart / .freezed.dart suffixes
        out.add(toSnake(p.substring(0, dot)) + p.substring(dot));
      }
    } else {
      out.add(filesOnly ? p : toSnake(p));
    }
  }
  return out.join('/');
}

String _newRootPath(String rootRel, Map<String, String> rename) {
  if (!rootRel.startsWith('lib/')) return rootRel;
  final mapped = rename[rootRel.substring(4)];
  return mapped == null ? rootRel : 'lib/$mapped';
}

// ---------------------------------------------------------------- file system

void _move(String root, String from, String to, bool useGit) {
  final dst = File(_join(root, to));
  dst.parent.createSync(recursive: true);
  if (useGit) {
    final r = Process.runSync('git', ['mv', '-f', from, to], workingDirectory: root);
    if (r.exitCode == 0) return;
    // untracked file -> plain rename below
  }
  File(_join(root, from)).renameSync(dst.path);
}

bool _isGitRepo(String root) {
  try {
    final r = Process.runSync('git', ['rev-parse', '--is-inside-work-tree'], workingDirectory: root);
    return r.exitCode == 0 && r.stdout.toString().trim() == 'true';
  } catch (_) {
    return false;
  }
}

List<File> _listFiles(Directory dir) {
  final result = <File>[];
  for (final e in dir.listSync(followLinks: false)) {
    final name = e.uri.pathSegments.where((s) => s.isNotEmpty).last;
    if (e is Directory) {
      if (_skipDirs.contains(name)) continue;
      result.addAll(_listFiles(e));
    } else if (e is File) {
      result.add(e);
    }
  }
  return result;
}

void _deleteEmptyDirs(Directory dir) {
  for (final e in dir.listSync(followLinks: false)) {
    if (e is Directory) _deleteEmptyDirs(e);
  }
  if (dir.listSync().isEmpty && _rel(Directory.current.path, dir.path) != 'lib') {
    dir.deleteSync();
  }
}

// ---------------------------------------------------------------- paths (posix)

String _join(String a, String b) => '$a${Platform.pathSeparator}${b.replaceAll('/', Platform.pathSeparator)}';

String _rel(String base, String full) {
  var b = base.replaceAll('\\', '/');
  final f = full.replaceAll('\\', '/');
  if (!b.endsWith('/')) b = '$b/';
  return f.startsWith(b) ? f.substring(b.length) : f;
}

String _dirname(String p) {
  final i = p.lastIndexOf('/');
  return i == -1 ? '' : p.substring(0, i);
}

String? _normalize(String p) {
  final out = <String>[];
  for (final s in p.split('/')) {
    if (s.isEmpty || s == '.') continue;
    if (s == '..') {
      if (out.isEmpty) return null;
      out.removeLast();
    } else {
      out.add(s);
    }
  }
  return out.join('/');
}

String _relative(String fromDir, String to) {
  final a = fromDir.split('/').where((s) => s.isNotEmpty).toList();
  final b = to.split('/').where((s) => s.isNotEmpty).toList();
  var i = 0;
  while (i < a.length && i < b.length - 1 && a[i] == b[i]) {
    i++;
  }
  final ups = List.filled(a.length - i, '..');
  return [...ups, ...b.sublist(i)].join('/');
}

String _packageName(String pubspec) {
  final m = RegExp(r'^name:\s*([A-Za-z0-9_]+)', multiLine: true).firstMatch(pubspec);
  if (m == null) _fail('Could not read "name:" from pubspec.yaml');
  return m.group(1)!;
}

Never _fail(String msg) {
  stderr.writeln('Error: $msg');
  exit(1);
}
