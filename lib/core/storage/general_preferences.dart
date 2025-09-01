import 'dart:convert';

import 'package:app_inventario/models/auth_models.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GeneralPreferences {
  static late SharedPreferences _preferences;

  static const _keyGeneralP = 'ileGeneralP';

  static final generalPreferences = GeneralPreferencesModel(
    isLogged: false,
    accessToken: '',
    statusService: 'Inicar servicio',
  );

  static Future init() async =>
      _preferences = await SharedPreferences.getInstance();

  static Future setGeneralPreferences(GeneralPreferencesModel value) async {
    final json = jsonEncode(value.toJson());
    await _preferences.setString(_keyGeneralP, json);
  }

  static GeneralPreferencesModel getGeneralPreferences() {
    final json = _preferences.getString(_keyGeneralP);
    return json == null
        ? generalPreferences
        : GeneralPreferencesModel.fromJson(jsonDecode(json));
  }
}
