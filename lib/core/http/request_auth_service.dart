import 'dart:convert';
import 'dart:developer';
import 'dart:io';
import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'package:app_inventario/core/storage/general_preferences.dart';
import 'package:app_inventario/models/api_model.dart';
import 'package:app_inventario/core/http/http_authtenticaded_service.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';

class RequestAuthService {
  final httpNoAuthClient = AuthenticatedHttpClient();
  final gp = GeneralPreferences.getGeneralPreferences();
  Future<ApiResponse> post({
    Map<String, dynamic> body = const {},
    String endPoint = Environment.baseApiUrl,
  }) async {
    ApiResponse responseApi = ApiResponse();
    return httpNoAuthClient
        .post(Uri.parse(endPoint), body: jsonEncode(body))
        .then((http.Response response) {
          final int statusCode = response.statusCode;
          final resp = json.decode(response.body);
          responseApi.statusCode = statusCode;
          if (statusCode != 200 && statusCode != 201) {
            var message = resp['message'] ?? resp['body']['msg'];
            throw Exception("$message");
          }
          responseApi.data = resp;
          return responseApi;
        })
        .catchError((e) {
          responseApi.status = false;
          responseApi.message = e.message ?? e.toString();
          responseApi.data = {};
          return responseApi;
        });
  }

  Future<ApiResponse> patch({
    Map<String, dynamic>? body = const {},
    String endPoint = Environment.baseApiUrl,
  }) async {
    ApiResponse responseApi = ApiResponse();
    return httpNoAuthClient
        .patch(Uri.parse(endPoint), body: jsonEncode(body))
        .then((http.Response response) {
          final int statusCode = response.statusCode;
          final resp = json.decode(response.body);
          log(responseApi.statusCode.toString());
          responseApi.statusCode = statusCode;

          if (statusCode != 200 && statusCode != 201) {
            var message = resp['message'] ?? resp['body']['msg'];
            throw Exception("$message");
          }

          responseApi.data = resp;
          return responseApi;
        })
        .catchError((e) {
          responseApi.status = false;
          responseApi.message = e.message ?? e.toString();
          responseApi.data = {};
          return responseApi;
        });
  }

  Future<ApiResponse> get({String endPoint = Environment.baseApiUrl}) async {
    ApiResponse responseApi = ApiResponse();
    return httpNoAuthClient
        .get(Uri.parse(endPoint))
        .then((http.Response response) {
          final int statusCode = response.statusCode;
          final resp = json.decode(response.body);
          responseApi.statusCode = statusCode;
          if (statusCode != 200 && statusCode != 201) {
            throw Exception("${resp['message']}");
          }
          responseApi.data = resp;
          return responseApi;
        })
        .catchError((e) {
          responseApi.status = false;
          responseApi.message = e.message ?? e.toString();
          responseApi.data = {};
          log(e.toString());
          return responseApi;
        });
  }

  Future<ApiResponse> downloadFile(String url, String savePath) async {
    ApiResponse responseApi = ApiResponse();
    try {
      final response = await httpNoAuthClient.get(Uri.parse(url));

      final int statusCode = response.statusCode;
      if (statusCode != 200) {
        responseApi.status = false;
        responseApi.message = "Error descargando archivo ($statusCode)";
        return responseApi;
      }

      final file = File(savePath);
      await file.writeAsBytes(response.bodyBytes);

      responseApi.status = true;
      responseApi.data = {"path": savePath};
      return responseApi;
    } catch (e) {
      responseApi.status = false;
      responseApi.message = e.toString();
      responseApi.data = {};
      return responseApi;
    }
  }

  Future<ApiResponse> delete({String endPoint = Environment.baseApiUrl}) async {
    ApiResponse responseApi = ApiResponse();
    return httpNoAuthClient
        .delete(Uri.parse(endPoint))
        .then((http.Response response) {
          log(response.body);
          final int statusCode = response.statusCode;
          final resp = json.decode(response.body);
          responseApi.statusCode = statusCode;
          if (statusCode != 200 && statusCode != 201) {
            throw Exception("${resp['message']}");
          }
          responseApi.data = resp;
          return responseApi;
        })
        .catchError((e) {
          responseApi.status = false;
          responseApi.message = e.message ?? e.toString();
          responseApi.data = {};
          return responseApi;
        });
  }

  Future<ApiResponse> uploadImage(
    String filePath,
    String endPoint, {
    String fieldName = 'file',
  }) async {
    final responseApi = ApiResponse();

    try {
      final file = File(filePath);
      if (!await file.exists()) {
        responseApi.status = false;
        responseApi.message = 'Archivo no encontrado: $filePath';
        log('Error: Archivo no encontrado: $filePath');
        return responseApi;
      }

      final request = http.MultipartRequest('POST', Uri.parse(endPoint));
      request.headers.addAll({
        'Authorization': 'Bearer ${gp.accessToken}',
        'Accept': 'application/json',
      });
      MediaType? contentType;
      final extension = filePath.toLowerCase().split('.').last;
      switch (extension) {
        case 'jpg':
        case 'jpeg':
          contentType = MediaType('image', 'jpeg');
          break;
        case 'png':
          contentType = MediaType('image', 'png');
          break;
        case 'gif':
          contentType = MediaType('image', 'gif');
          break;
        case 'webp':
          contentType = MediaType('image', 'webp');
          break;
        default:
          contentType = MediaType('image', 'jpeg');
      }

      final multipartFile = await http.MultipartFile.fromPath(
        fieldName,
        filePath,
        contentType: contentType,
      );
      request.files.add(multipartFile);

      final streamed = await request.send();
      final resp = await http.Response.fromStream(streamed);

      responseApi.statusCode = resp.statusCode;

      if (resp.statusCode == 200 || resp.statusCode == 201) {
        responseApi.status = true;
        String responseBody = resp.body;
        if (responseBody.startsWith('"') && responseBody.endsWith('"')) {
          responseBody = responseBody.substring(1, responseBody.length - 1);
        }
        responseApi.data = responseBody;
      } else {
        responseApi.status = false;
        responseApi.message = resp.body;
        log('Error subiendo imagen: ${resp.statusCode} - ${resp.body}');
      }
    } catch (e) {
      responseApi.status = false;
      responseApi.message = 'Error subiendo imagen: ${e.toString()}';
      log('Excepción subiendo imagen: ${e.toString()}');
    }

    return responseApi;
  }
}
