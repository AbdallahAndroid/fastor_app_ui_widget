import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/custom_widget/share/share_files_dialog.dart';
import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

enum FileLauncherResult { shared, dismissed, openedInBrowser, failed }

class FileIntentHelper {
  FileIntentHelper._();

  static Future<FileLauncherResult> shareFromUrl(
     {
       required String url,
    String? fileName,
    Map<String, dynamic>? headers,
    Rect? sharePositionOrigin,
  }) async {
    Log.k('FileLauncherIntent', 'shareFromUrl() url: $url');
    try {
      final file = await _fetch(url, fileName: fileName, headers: headers);

      final result = await SharePlus.instance.share(
        ShareParams(
          files: [file.xFile],
          fileNameOverrides: [file.name],
          sharePositionOrigin: sharePositionOrigin,
        ),
      );
      Log.k('FileLauncherIntent', 'shareFromUrl() ${result.status}');
      return _toResult(result.status);
    } catch (e) {
      Log.e('FileLauncherIntent: cannot share $url : $e, opening browser');
      return await openInBrowser(url)
          ? FileLauncherResult.openedInBrowser
          : FileLauncherResult.failed;
    }
  }



  /// Shows a dialog listing every file of [urls] by name. Nothing is
  /// downloaded here: a file is fetched only when the user taps it in the
  /// dialog. With a single file the dialog is skipped and that file is
  /// shared right away.
  static Future<void> shareManyUrl(
    BuildContext context, {
    required List<String> urls,
    required String documentName,
  }) {
    final links = urls.where((u) => u.trim().isNotEmpty).toList();
    Log.k('FileLauncherIntent', 'shareManyUrl() ${links.length} url(s)');
    if (links.isEmpty) return Future.value();

    // One file only: no need for the dialog, share it right away.
    if (links.length == 1) {
      final url = links.first;
      final box = context.findRenderObject() as RenderBox?;
      final origin = box == null || !box.hasSize
          ? null
          : box.localToGlobal(Offset.zero) & box.size;
      final prefix =
          documentName.trim().isEmpty ? '' : '${documentName.trim()}_';
      return shareFromUrl(
        url: url,
        fileName: '$prefix${ShareFilesDialog.fileNameFromUrl(url)}',
        sharePositionOrigin: origin,
      );
    }

    return showDialog<void>(
      context: context,
      builder: (_) => ShareFilesDialog(urls: links, documentName: documentName),
    );
  }

  static Future<bool> openInBrowser(String url) async {
    try {
      final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (e) {
      Log.e('FileLauncherIntent: cannot open browser for $url : $e');
      return false;
    }
  }

  ///--------------------------------------------------------------- private

  static final RegExp _unsafeFileNameChars = RegExp(r'[\\/:*?"<>|]');


  /// Uses the server's Content-Type, or guesses it from the URL extension.
  static String? _mimeType(String? contentType, String path) {
    final fromHeader = contentType?.split(';').first.trim().toLowerCase();
    if (fromHeader != null &&
        fromHeader.isNotEmpty &&
        fromHeader != 'application/octet-stream') {
      return fromHeader;
    }
    final extension = p.extension(path).replaceFirst('.', '').toLowerCase();
    return _extensionByMimeType.entries
        .where((e) => e.value == extension)
        .map((e) => e.key)
        .firstOrNull;
  }

  /// Receiving apps pick a viewer from the extension, so make sure there is one.
  static String _fileName(String? fileName, Uri uri, String? mimeType) {
    var name = (fileName != null && fileName.trim().isNotEmpty)
        ? fileName.trim()
        : (uri.pathSegments.isNotEmpty ? uri.pathSegments.last : '');
    name = Uri.decodeComponent(name).replaceAll(_unsafeFileNameChars, '_');
    if (name.isEmpty) name = 'file';
    if (p.extension(name).isEmpty) {
      final extension = _extensionByMimeType[mimeType];
      if (extension != null) name = '$name.$extension';
    }
    return name;
  }

  static const Map<String, String> _extensionByMimeType = {
    'application/pdf': 'pdf',
    'application/msword': 'doc',
    'application/vnd.openxmlformats-officedocument.wordprocessingml.document':
        'docx',
    'application/vnd.ms-excel': 'xls',
    'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet': 'xlsx',
    'application/vnd.ms-powerpoint': 'ppt',
    'application/vnd.openxmlformats-officedocument.presentationml.presentation':
        'pptx',
    'application/zip': 'zip',
    'text/plain': 'txt',
    'text/csv': 'csv',
    'image/jpeg': 'jpg',
    'image/png': 'png',
    'image/gif': 'gif',
    'image/heic': 'heic',
    'image/webp': 'webp',
    'video/mp4': 'mp4',
    'video/quicktime': 'mov',
    'audio/mpeg': 'mp3',
    'audio/mp4': 'm4a',
    'audio/aac': 'aac',
  };

  static FileLauncherResult _toResult(ShareResultStatus status) =>
      switch (status) {
        ShareResultStatus.success => FileLauncherResult.shared,
        ShareResultStatus.dismissed => FileLauncherResult.dismissed,
        ShareResultStatus.unavailable => FileLauncherResult.shared,
      };

  /// Fetches [url] into memory only (nothing is written to Downloads).
  static Future<_FetchedFile> _fetch(
    String url, {
    String? fileName,
    String namePrefix = '',
    Map<String, dynamic>? headers,
  }) async {
    final uri = Uri.parse(url.startsWith('http') ? url : 'https://$url');
    final response = await Dio().getUri<List<int>>(
      uri,
      options: Options(responseType: ResponseType.bytes, headers: headers),
    );
    final bytes = Uint8List.fromList(response.data ?? const []);
    if (bytes.isEmpty) throw Exception('empty file');

    final mimeType = _mimeType(
      response.headers.value(Headers.contentTypeHeader),
      uri.path,
    );
    final name = '$namePrefix${_fileName(fileName, uri, mimeType)}';
    return _FetchedFile(
      name: name,
      xFile: XFile.fromData(bytes, name: name, mimeType: mimeType),
    );
  }
}

class _FetchedFile {
  const _FetchedFile({required this.name, required this.xFile});

  final String name;
  final XFile xFile;
}
