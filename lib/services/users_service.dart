import 'dart:convert';
import 'dart:developer';
import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/http/request_auth_service.dart';
import 'package:app_inventario/models/users_model.dart';
import 'package:app_inventario/models/api_model.dart';

class UserService {
  final RequestAuthService _requestClient = RequestAuthService();
  Future<ResponseServicesModel> getUsuarios(String agencia) async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/getUsuarios/$agencia',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    final usuariosList = usuariosResponseFromJson(jsonEncode(resp.data));
    log(usuariosList.toString());
    return ResponseServicesModel(success: true, data: usuariosList);
  }
}
