import 'dart:io' show Platform, File, Directory;
import 'package:app_inventario/core/http/request_auth_service.dart';
import 'package:app_inventario/models/api_model.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

Future<String> resolveSavePath(String filename) async {
  if (Platform.isAndroid) {
    // Usar directorio seguro de la aplicación
    final appDocDir = await getApplicationDocumentsDirectory();
    final downloadsDir = Directory(p.join(appDocDir.path, 'Downloads'));
    if (!await downloadsDir.exists()) {
      await downloadsDir.create(recursive: true);
    }
    return p.join(downloadsDir.path, filename);
  } else if (Platform.isIOS) {
    final docs = await getApplicationDocumentsDirectory();
    return p.join(docs.path, filename);
  } else {
    final dl = await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
    return p.join(dl.path, filename);
  }
}

Future<ApiResponse> downloadZipToPath({
  required String url,
  required String savePath,
}) async {
  await File(savePath).parent.create(recursive: true);
  return RequestAuthService().downloadFile(url, savePath);
}

Future<ApiResponse> downloadZipAuto({
  required String url,
  required String fileName,
}) async {
  final savePath = await resolveSavePath(fileName);
  return downloadZipToPath(url: url, savePath: savePath);
}
