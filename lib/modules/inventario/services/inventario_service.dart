import 'dart:convert';
import 'dart:developer';
import 'package:open_filex/open_filex.dart';
import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/http/request_auth_service.dart';
import 'package:app_inventario/core/utils/file_downloander.dart';
import 'package:app_inventario/models/activo_inve_model.dart';
import 'package:app_inventario/models/api_model.dart';
import 'package:app_inventario/models/inventario_detail_model.dart';
import 'package:app_inventario/models/inventario_list_model.dart';
import 'package:app_inventario/models/post_invt_model.dart';

class InventarioService {
  final RequestAuthService _requestClient = RequestAuthService();
  Future<ResponseServicesModel> getInventarios(String user) async {
    final resp = await _requestClient.get(
      endPoint:
          '${Environment.baseApiUrl}inventario/getInventariosByUser/$user',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }

    final inventariosList = inventarioListResFromJson(jsonEncode(resp.data));
    return ResponseServicesModel(success: true, data: inventariosList);
  }

  Future<ResponseServicesModel> getInventarioDetail(String id) async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/getInvById/$id',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    final inventario = InventarioRes.fromJson(resp.data);
    return ResponseServicesModel(success: true, data: inventario);
  }

  Future<ResponseServicesModel> initInventario(InventarioFormModel data) async {
    final resp = await _requestClient.post(
      endPoint: '${Environment.baseApiUrl}inventario/initInventario',
      body: data.toJson(),
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    PostInvResponse postRes = PostInvResponse.fromJson(resp.data);

    return ResponseServicesModel(success: true, data: postRes);
  }

  Future<ResponseServicesModel> getReport(dynamic id) async {
    try {
      final fileName = 'inventario_$id.pdf';
      final savePath = await resolveSavePath(fileName);

      final resp = await _requestClient.downloadFile(
        '${Environment.baseApiUrl}inventario/generteReport/$id',
        savePath,
      );

      if (!resp.status) {
        log("Error downloading file: ${resp.message}");
        return ResponseServicesModel(success: false, message: resp.message);
      }
      await OpenFilex.open(savePath);
      return ResponseServicesModel(success: true);
    } catch (e) {
      log('Error in getReport: $e');
      return ResponseServicesModel(
        success: false,
        message: 'Error generando reporte: ${e.toString()}',
      );
    }
  }

  Future<ResponseServicesModel> inventariarActivo(
    ActivoInventarioForm data,
  ) async {
    final resp = await _requestClient.post(
      endPoint: '${Environment.baseApiUrl}inventario/activoInventario',
      body: data.toJson(),
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }

    ActivoInventariadoResponse respAcvInv = ActivoInventariadoResponse.fromJson(
      resp.data,
    );
    return ResponseServicesModel(success: true, data: respAcvInv);
  }

  Future<ResponseServicesModel> finalizarInvetario(int id) async {
    final resp = await _requestClient.get(
      endPoint: '${Environment.baseApiUrl}inventario/finInventario/$id',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    final finInventario = FinInventarioResponse.fromJson(resp.data);
    return ResponseServicesModel(success: true, data: finInventario);
  }

  Future<ResponseServicesModel> deleteInventario(int id) async {
    final resp = await _requestClient.delete(
      endPoint: '${Environment.baseApiUrl}inventario/deleteInv/$id',
    );
    if (!resp.status) {
      return ResponseServicesModel(success: false, message: resp.message);
    }
    return ResponseServicesModel(
      success: true,
      message: 'Eliminado correctamente',
    );
  }
}
