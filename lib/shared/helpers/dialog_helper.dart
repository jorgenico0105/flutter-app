import 'package:app_inventario/common/configs/text.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class DialogHelper {
  static Future<bool> confirmDialogoCustom(
    BuildContext context,
    Widget message, {
    String title = 'Confirm Dialog',
    String footer = '',
    String confirmText = TextoGlobal.ok,
    String cancelText = TextoGlobal.cerrar,
    bool dismissible = false,
  }) {
    return showCupertinoDialog<bool>(
      context: context,
      barrierDismissible: dismissible,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Stack(
            children: [
              message,
              if (footer.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: Text(
                    footer,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                confirmText,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              ),
            ),
            ElevatedButton(
              style: ButtonStyle(
                backgroundColor: WidgetStateProperty.all<Color>(Colors.red),
              ),
              onPressed: () => Navigator.pop(context, false),
              child: Text(
                cancelText,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        );
      },
    ).then((value) {
      if (value == null) return false;
      return value;
    });
  }

  void infDialog(
    BuildContext context,
    Widget message, {
    String title = 'Inf Dialog',
    String footer = '',
    String confirmText = TextoGlobal.ok,
    bool dismissible = true,
  }) {
    showDialog(
      context: context,
      barrierDismissible: dismissible,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(title),
          content: Stack(
            children: [
              message,
              if (footer.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 30),
                  child: Text(
                    footer,
                    style: const TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                ),
            ],
          ),
          actions: [
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                confirmText,
                style: const TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// Method to show notice progress
  showProgress(BuildContext context) {
    return showDialog(
      barrierColor: Colors.black.withValues(alpha: 0.7),
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          elevation: 0.0,
          backgroundColor: Colors.transparent,
          child: Container(
            color: Colors.transparent,
            padding: const EdgeInsets.all(10.0),
            child: const Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                CircularProgressIndicator(backgroundColor: Colors.white),
                SizedBox(height: 10.0),
                Text('Loading'),
                // new PageWidgetGlobal().labelTextTitulo(
                //     localization!.t('principal.labelWait'),
                //     PageColor.COLOR_WHITE,
                //     14,
                //     false),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Method to hide notice progress
  hideProgress(BuildContext scaffoldKey) {
    Navigator.of(scaffoldKey).pop();
  }
}
