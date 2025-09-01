import 'dart:convert';

import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/http/request_auth_service.dart';
import 'package:app_inventario/models/activo_edit_model.dart';
import 'package:app_inventario/models/activo_model.dart';
import 'package:app_inventario/models/activos_list_model.dart';
import 'package:app_inventario/models/api_model.dart';
import 'package:app_inventario/models/categoria_model.dart';

class ActivosService {
  final RequestAuthService _requestClient = RequestAuthService();
  Future<ResponseServicesModel> getOneActivo(int id) async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/activo/$id',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    final activo = ActivoResponse.fromJson(resp.data);
    return ResponseServicesModel(success: true, data: activo);
  }

  Future<ResponseServicesModel> getAllActivosAgencia(String id) async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/activos/$id',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    final activosList = activosListResponseFromJson(jsonEncode(resp.data));
    return ResponseServicesModel(success: true, data: activosList);
  }

  Future<ResponseServicesModel> getCategorias() async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/categorias',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }

    final categrias = categoriaFromJson(jsonEncode(resp.data));

    return ResponseServicesModel(success: true, data: categrias);
  }

  Future<ResponseServicesModel> editActivo(int id, ActivoPatch data) async {
    final resp = await _requestClient.patch(
      endPoint: '${Environment.baseApiUrl}inventario/editActivo/$id',
      body: data.toJson(),
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    return ResponseServicesModel(success: true);
  }

  Future<ResponseServicesModel> uploadImg(String file) async {
    final resp = await _requestClient.uploadImage(
      file,
      '${Environment.baseApiUrl}inventario/uploadActivoImg',
      fieldName: 'foto',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    return ResponseServicesModel(success: true, data: resp.data);
  }

  Future<ResponseServicesModel> getActivoByQrId(String qrId) async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/activoByQr/$qrId',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    final activo = ActivoResponse.fromJson(resp.data);
    return ResponseServicesModel(success: true, data: activo);
  }
}
