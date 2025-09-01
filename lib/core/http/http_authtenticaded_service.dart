import 'dart:developer';
import 'package:http/http.dart' as http;
import 'package:app_inventario/core/storage/general_preferences.dart';

class AuthenticatedHttpClient extends http.BaseClient {
  final http.Client _inner = http.Client();
  final bool enableLogs = false;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final gp = GeneralPreferences.getGeneralPreferences();

    request.headers.putIfAbsent('accept', () => 'application/json');

    if (request is http.Request && request.bodyBytes.isNotEmpty) {
      request.headers['content-type'] = 'application/json; charset=UTF-8';
    }
    if (gp.isLogged && gp.accessToken.isNotEmpty) {
      request.headers['Authorization'] = 'Bearer ${gp.accessToken}';
    }

    if (enableLogs) log('→ ${request.method} ${request.url}');
    final res = await _inner.send(request);
    if (enableLogs) log('← ${res.statusCode} ${request.url}');
    return res;
  }
}
