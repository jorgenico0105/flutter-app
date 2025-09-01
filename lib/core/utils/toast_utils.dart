import 'package:app_inventario/common/themes/app_theme.dart';
import 'package:flash/flash.dart';
import 'package:flutter/material.dart';

enum TiposAlertas { info, warning, error, success }

class CustomToast {
  static Map<String, ItemToast> tiposAlertas = {
    'info': ItemToast(
      color: Colors.white,
      icon: const Icon(Icons.info),
      background: Colors.blue,
    ),
    'warning': ItemToast(
      color: Colors.white,
      icon: const Icon(Icons.warning),
      background: Colors.orange,
    ),
    'error': ItemToast(
      color: Colors.white,
      icon: const Icon(Icons.dangerous),
      background: Colors.red,
    ),
    'success': ItemToast(
      color: Colors.white,
      icon: const Icon(Icons.check),
      background: colorSeed,
    ),
  };
  static showToast({
    required BuildContext context,
    required String texto,
    TiposAlertas tipo = TiposAlertas.info,
  }) {
    showFlash(
      context: context,
      duration: const Duration(seconds: 3),
      builder: (BuildContext context, FlashController<dynamic> controller) {
        return Flash(
          controller: controller,
          position: FlashPosition.bottom,
          child: FlashBar(
            backgroundColor: tiposAlertas[tipo.name]!.background,
            content: Text(texto),
            controller: controller,
            contentTextStyle: const TextStyle(fontWeight: FontWeight.w500),
            icon: tiposAlertas[tipo.name]!.icon,
            iconColor: tiposAlertas[tipo.name]!.color,
          ),
        );
      },
    );
  }
}

class ItemToast {
  Icon icon;
  Color color;
  Color background;
  ItemToast({
    required this.color,
    required this.icon,
    required this.background,
  });
}
