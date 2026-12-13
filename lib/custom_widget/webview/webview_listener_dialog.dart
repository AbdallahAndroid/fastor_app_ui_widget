import 'package:fastor_app_ui_widget/core/utils/device/device_tools.dart';
import 'package:fastor_app_ui_widget/core/utils/log/log.dart';
import 'package:fastor_app_ui_widget/custom_widget/scaffold/scaffold_app.dart';
import 'package:fastor_app_ui_widget/custom_widget/progress_view/progress_circle_app.dart';
import 'package:flutter/material.dart';

import 'package:webview_flutter/webview_flutter.dart';

class WebviewWithListenerDialog extends StatefulWidget {
  String url;

  // Function(int progress) onProgress;
  // Function(HttpAuthRequest p0) onAuthError;
  // Function(WebResourceError e) onError;
  Function(String url) onFinished;

  WebviewWithListenerDialog(
      {required this.url,
      // required this.onProgress,
      // required this.onAuthError,
      // required this.onError,
      required this.onFinished});

  @override
  State<StatefulWidget> createState() {
    return _WebviewState();
  }
}

class _WebviewState extends State<WebviewWithListenerDialog> {
  late WebViewController _controller;

  bool isLoadingPage = true;

  @override
  void initState() {
    setupController();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldApp(
        shapeTransparent: true,
        shapeTransparentColor: Colors.black.withOpacity(0.5),
        body: Stack(
          children: [
            webview(),
            if (isLoadingPage)
              Positioned(
                child: ProgressCircleApp(color:  Colors.blue, size: 50 ),
                left: 0,
                right: 0,
                top: 0,
                bottom: 0,
              )
          ],
        ));
  }

  webview() {
    return Center(
      child: Container(
        width: DeviceTools.getWidth(context) * 0.9,
        height: DeviceTools.getHeightInsideSafeArea(context) * 0.8,
        child: WebViewWidget(controller: _controller),
      ),
    );
  }
  void setupController() {
    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setNavigationDelegate(NavigationDelegate(
        onPageStarted: (String url) {
          Log.i('setupController()- started loading: $url');
          setState(() {
            isLoadingPage = true;
          });
        },
        onPageFinished: (String url) {
          Log.i('setupController()- finished loading: $url');
          setState(() {
            isLoadingPage = false;
          });
          widget.onFinished(url);
        },
        onUrlChange: (UrlChange? change) {
          if (change != null && change.url != null) {
            debugPrint('URL changed to: ${change.url}');
            Log.i('setupController()- URL changed to:  ${change.url}');
            setState(() {
              isLoadingPage = true;
            });
          }
        },
      ))
      ..loadRequest(Uri.parse(widget.url));
  }
}
