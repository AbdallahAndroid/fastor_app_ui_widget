import 'dart:convert';
import 'dart:math';
import 'dart:ui';

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

class TempTestLog extends Interceptor {
  static const int pad = 23;
  static const int width = 75;

  /// Parts of a path whose whole answer is printed.
  static const List<String> full = [];
  static const int fullLength = 1400;

  /// Part of a path and the fields that are printed for each item of its list.
  static const Map<String, List<String>> pick = {};

  static String? _picked(String path, dynamic data) {
    for (final e in pick.entries) {
      if (!path.contains(e.key)) continue;
      final list = data is List ? data : (data is Map ? data.values.whereType<List>().expand((x) => x).toList() : const []);
      if (list.isEmpty) return null;
      return list.whereType<Map>().map((m) => e.value.map((f) => _at(m, f)).join('/')).join(' ; ');
    }
    return null;
  }

  static String _at(dynamic v, String path) {
    for (final part in path.split('.')) {
      v = v is Map ? v[part] : null;
    }
    return '$v';
  }

  static void attach(Dio dio) {
    dio.interceptors.removeWhere((i) => i is TempTestLog);
    dio.interceptors.add(TempTestLog());
  }

  static void install() {
    final old = FlutterError.onError;
    FlutterError.onError = (details) {
      line('!!! FLUTTER ${details.exceptionAsString().split('\n').take(2).join(' ')} | ${details.context ?? ''}');
      old?.call(details);
    };
    PlatformDispatcher.instance.onError = (error, stack) {
      line('!!! DART $error | ${stack.toString().split('\n').where((l) => l.contains('package:') && !l.contains('package:flutter/')).take(3).join(' ')}');
      return false;
    };
  }

  static void line(String text) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ');
    for (var i = 0; i < clean.length; i += width) {
      // ignore: avoid_print
      print('${' ' * pad}${clean.substring(i, min(i + width, clean.length))}');
    }
  }

  static String _cut(String text, int length) => text.length > length ? '${text.substring(0, length)}...' : text;

  static dynamic _mask(dynamic v) {
    if (v is Map) {
      return v.map((k, x) => MapEntry('$k', RegExp('password|otp|token', caseSensitive: false).hasMatch('$k') ? '***' : _mask(x)));
    }
    if (v is List) return v.map(_mask).toList();
    if (v is FormData) {
      return {
        for (final f in v.fields) f.key: RegExp('password|otp|token', caseSensitive: false).hasMatch(f.key) ? '***' : f.value,
        for (final f in v.files) '${f.key}#${v.files.indexOf(f)}': '${f.value.filename} ${f.value.length}b',
      };
    }
    return v;
  }

  static String _json(dynamic v) {
    try {
      return jsonEncode(_mask(v)).replaceAll('"', '');
    } catch (_) {
      return '$v';
    }
  }

  static String _brief(dynamic d) {
    if (d is List) return 'List(${d.length})';
    if (d is! Map) return '$d';
    final parts = <String>[];
    _mask(d).forEach((k, v) {
      if (v is List) {
        parts.add('$k[${v.length}]');
      } else if (v is Map) {
        parts.add('$k{${_cut(_json(v), 90)}}');
      } else {
        parts.add('$k=$v');
      }
    });
    return parts.join(' ');
  }

  static void _print(RequestOptions r, int? status, dynamic data, String note) {
    final ms = DateTime.now().millisecondsSinceEpoch - (r.extra['t0'] as int? ?? 0);
    final uri = r.uri;
    final path = uri.path + (uri.query.isEmpty ? '' : '?${Uri.decodeFull(uri.query)}');
    line('[$status] ${r.method} $path ${ms}ms $note');
    final isWrite = r.method != 'GET';
    if (isWrite) line('  BODY ${_cut(_json(r.data), 640)}');
    final isBad = status == null || status >= 400;
    if (isBad) {
      line('  BAD ${_cut(_json(data), 800)}');
      return;
    }
    if (full.any(path.contains)) {
      line('  FULL ${_cut(_json(data is Map ? data['data'] ?? data : data), fullLength)}');
      return;
    }
    final picked = _picked(path, data is Map ? data['data'] ?? data : data);
    if (picked != null) line('  LIST ${_cut(picked, fullLength)}');
    final message = data is Map && isWrite ? '${data['message']} | ' : '';
    line('  = $message${_cut(_brief(data is Map ? data['data'] ?? data : data), isWrite ? 400 : 230)}');
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.extra['t0'] = DateTime.now().millisecondsSinceEpoch;
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    _print(response.requestOptions, response.statusCode, response.data, '');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _print(err.requestOptions, err.response?.statusCode, err.response?.data, '${err.type.name} ${err.message ?? ''}'.split('\n').first);
    handler.next(err);
  }
}
