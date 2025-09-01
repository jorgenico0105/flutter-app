// ignore_for_file: constant_identifier_names

class Environment {
  // static const String baseUrl = 'https://intranet.ile.com.ec/integrador-api';
  // static const String baseUrl = 'http://172.16.10.95:3000';

  static const String app = 'app_inv';
  static const String loginUrl = 'https://intranet.ile.com.ec/suap-api';
  static const String baseUrl = 'http://172.16.10.93:3000';
  static const String baseApiUrl = '$baseUrl/api/';
  static const String authApiUrl = '$loginUrl/api/';
  static const String imgsApiUrl = '${baseApiUrl}inventario/getImagesActivos';
  static List<Agencia> coile = [
    Agencia(id: "215", nombre: "Sangolqui"),
    Agencia(id: "201", nombre: "Alamos"),
    Agencia(id: "209", nombre: "Cuenca"),
    Agencia(id: "211", nombre: "El Carmen"),
    Agencia(id: "212", nombre: "Guayaquil Sur"),
    Agencia(id: "204", nombre: "Libertad"),
    Agencia(id: "208", nombre: "Loja"),
    Agencia(id: "205", nombre: "Machala"),
    Agencia(id: "202", nombre: "Manabi"),
    Agencia(id: "207", nombre: "Milagro"),
    Agencia(id: "203", nombre: "Quevedo"),
    Agencia(id: "213", nombre: "SantaRosa"),
    Agencia(id: "216", nombre: "Tulcan"),
    Agencia(id: "210", nombre: "Vergeles"),
  ];
  static List<Agencia> gr = [
    Agencia(id: "303", nombre: "Ambato"),
    Agencia(id: "313", nombre: "Babahoyo"),
    Agencia(id: "312", nombre: "Daule"),
    Agencia(id: "307", nombre: "Esmeraldas"),
    Agencia(id: "302", nombre: "Ibarra"),
    Agencia(id: "305", nombre: "Lago"),
    Agencia(id: "314", nombre: "Macara"),
    Agencia(id: "308", nombre: "Puyo"),
    Agencia(id: "309", nombre: "Quito Extremo"),
    Agencia(id: "301", nombre: "Quito Norte"),
    Agencia(id: "306", nombre: "Quito Sur"),
    Agencia(id: "311", nombre: "Riobamba"),
    Agencia(id: "304", nombre: "SantoDomingo"),
  ];
  static final Map<String, String> coileMap = {
    for (var a in coile) a.id: a.nombre,
  };

  static final Map<String, String> grMap = {for (var a in gr) a.id: a.nombre};
  static final Map<String, String> agenciasMap = {
    for (var a in [...coile, ...gr]) a.id: a.nombre,
  };
}

class Agencia {
  final String id;
  final String nombre;

  Agencia({required this.id, required this.nombre});
}
