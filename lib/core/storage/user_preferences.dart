import 'dart:convert';

import 'package:app_inventario/models/auth_models.dart'; // Usuario, RolUsuario, Rol, Perfil
import 'package:shared_preferences/shared_preferences.dart';

class UsuarioPreferences {
  static late SharedPreferences _preferences;

  static const _keyUser = 'ileUsuario';

  static final usuarioDefault = Usuario(
    id: 0,
    nombreUsuario: '',
    correo: '',
    estado: '',
    codigo: '',
    rolUsuario: const <RolUsuario>[],
  );

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<void> setUsuario(Usuario user) async {
    final jsonStr = jsonEncode(user.toJson());
    await _preferences.setString(_keyUser, jsonStr);
  }

  static Usuario getUsuario() {
    final jsonStr = _preferences.getString(_keyUser);
    if (jsonStr == null) return usuarioDefault;
    try {
      return Usuario.fromJson(jsonDecode(jsonStr));
    } catch (_) {
      return usuarioDefault;
    }
  }

  static Future<void> clear() async {
    await _preferences.remove(_keyUser);
  }
}
