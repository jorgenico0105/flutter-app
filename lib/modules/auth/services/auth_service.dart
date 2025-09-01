import 'dart:developer';

import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/http/request_auth_service.dart';
import 'package:app_inventario/core/storage/general_preferences.dart';
import 'package:app_inventario/core/storage/user_preferences.dart';
import 'package:app_inventario/models/api_model.dart';
import 'package:app_inventario/models/auth_models.dart';

class AuthService {
  final RequestAuthService _requestClient = RequestAuthService();

  //Llamadas
  Future<ResponseServicesModel> loginApp(CredencialesModel credenciales) async {
    final res = await _requestClient.post(
      body: credenciales.toJson(),
      endPoint: '${Environment.authApiUrl}auth',
    );
    if (res.status) {
      LoginResponse loginRes = LoginResponse.fromJson(res.data);
      log(loginRes.toString());
      if (loginRes.user.rolUsuario.isEmpty) {
        return ResponseServicesModel(
          success: false,
          data: {},
          message: 'Usuario no autorizado.',
        );
      }
      await _refreshUserPreferences(
        loginRes.user,
        loginRes.accessToken!,
        credenciales.empresa,
      );
      return ResponseServicesModel(success: true, data: loginRes);
    }
    return ResponseServicesModel(success: false, message: res.message);
  }

  Future _refreshUserPreferences(
    Usuario value,
    String accessToken,
    String empresa,
  ) async {
    final userPreferences = UsuarioPreferences.getUsuario();

    final user = userPreferences.copyWith(
      id: value.id,
      codigo: value.codigo,
      nombreUsuario: value.nombreUsuario,
      correo: value.correo,
      estado: value.estado,
      rolUsuario: value.rolUsuario,
    );

    await UsuarioPreferences.setUsuario(user);

    final generalPreferences = GeneralPreferences.getGeneralPreferences();
    final gp = generalPreferences.copyWith(
      isLogged: true,
      accessToken: accessToken,
    );
    await GeneralPreferences.setGeneralPreferences(gp);
  }

  Future<bool> logOut() async {
    try {
      GeneralPreferences.setGeneralPreferences(
        GeneralPreferences.generalPreferences,
      );
      UsuarioPreferences.setUsuario(UsuarioPreferences.usuarioDefault);

      return await Future.delayed(const Duration(milliseconds: 500), () {
        return true;
      });
    } catch (e) {
      return false;
    }
  }
}
