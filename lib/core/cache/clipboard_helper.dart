
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

//------------------------------------------------------------------------ widget

class ClipboardText extends StatelessWidget {
  ClipboardText(this.data);

  final String data;

  @override
  Widget build(BuildContext context) {
    var tapWidget =  InkWell(
      child: Text(data),
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: data));
      },
    );

    return Material(child: tapWidget );
  }
}

//------------------------------------------------------------------------ background

/// Was package:clipboard (FlutterClipboard). That package is unmaintained and pins
/// compileSdkVersion 33 in its own Android module, which AGP 9 rejects with a hard
/// CheckAarMetadata failure. Flutter's own Clipboard (package:flutter/services.dart)
/// does the same job with no extra dependency. Public API here is unchanged.
class ClipboardHelper {

  static Future save(String valueToSave ) async {
    await Clipboard.setData(ClipboardData(text: valueToSave ));
  }

  static Future<String> get() async{
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    return data?.text ?? '';
  }

}
