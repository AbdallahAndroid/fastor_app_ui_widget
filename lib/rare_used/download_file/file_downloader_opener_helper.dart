// import 'dart:io';
//
// import 'package:dio/dio.dart';
// import 'package:fastor_app_ui_widget/core/cache/user_helper.dart';
// import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
// import 'package:open_filex/open_filex.dart';
// import 'package:path/path.dart' as p;
// import 'package:path_provider/path_provider.dart';
//
//
// /// Opens files that need the user's login token in the device's native viewer.
// class FileDownloaderOpenerHelper {
//   FileDownloaderOpenerHelper._();
//
//   static final RegExp _unsafeFileNameChars = RegExp(r'[\\/:*?"<>|]');
//
//   /// Downloads [url] with the user's Bearer token (cached after the first
//   /// download), then opens it. Returns false if it couldn't be opened.
//   static Future<bool> downloadAndOpen({
//     required String url,
//     required String fileName,
//     String? mimeType,
//   }) async {
//     Log.k('FileDownloaderOpenerHelper', 'downloadAndOpen() url: $url');
//     try {
//       final path = await _downloadOnce(url: url, fileName: fileName);
//       final result = await OpenFilex.open(path, type: mimeType);
//       Log.k('FileDownloaderOpenerHelper', 'downloadAndOpen() ${result.type} ${result.message}');
//       return result.type == ResultType.done;
//     } catch (e) {
//       Log.e('FileDownloaderOpenerHelper: cannot open $url : $e');
//       return false;
//     }
//   }
//
//   static Future<String> _downloadOnce({
//     required String url,
//     required String fileName,
//   }) async {
//     final directory = Directory(
//       p.join((await getTemporaryDirectory()).path, 'authenticated_files'),
//     );
//     await directory.create(recursive: true);
//
//     final file = File(
//       p.join(directory.path, fileName.replaceAll(_unsafeFileNameChars, '_')),
//     );
//     if (await file.exists()) return file.path;
//
//     final token = await UserHelper.getToken();
//     // A half-downloaded file must never be mistaken for a finished one.
//     final partialPath = '${file.path}.part';
//     await Dio().download(
//       url,
//       partialPath,
//       options: Options(
//         headers: {
//           if (token != null && token.isNotEmpty)
//             'Authorization': 'Bearer $token',
//         },
//       ),
//     );
//     await File(partialPath).rename(file.path);
//     return file.path;
//   }
// }
