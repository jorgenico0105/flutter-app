import 'dart:convert';

import 'package:app_inventario/core/storage/general_preferences.dart';

class JwtUtils {
  Map<String, dynamic> getPayloadToken() {
    final gp = GeneralPreferences.getGeneralPreferences();
    String jwtToken = gp.accessToken;

    final parts = jwtToken.split('.');
    if (parts.length != 3) {
      throw Exception('invalid token');
    }

    final payload = _decodeBase64(parts[1]);
    final payloadMap = json.decode(payload);
    if (payloadMap is! Map<String, dynamic>) {
      throw Exception('invalid payload');
    }

    return payloadMap;
  }

  bool verificarTokenIsExpired() {
    try {
      final payloadMap = getPayloadToken();
      // Extrae la fecha de expiración
      final expiry = _extractExpiry(payloadMap);
      // Comprueba si ha expirado
      final isExpired = DateTime.now().isAfter(expiry);
      return isExpired;
    } catch (e) {
      return true;
    }
  }

  String _decodeBase64(String str) {
    String output = str.replaceAll('-', '+').replaceAll('_', '/');
    switch (output.length % 4) {
      case 0:
        break;
      case 2:
        output += '==';
        break;
      case 3:
        output += '=';
        break;
      default:
        throw Exception('Illegal base64url string!"');
    }
    return utf8.decode(base64Url.decode(output));
  }

  DateTime _extractExpiry(Map<String, dynamic> decodedToken) {
    final expiry = decodedToken['exp'];
    if (expiry == null) {
      throw Exception('expiry date is null');
    }
    return DateTime.fromMillisecondsSinceEpoch(expiry * 1000);
  }
}
