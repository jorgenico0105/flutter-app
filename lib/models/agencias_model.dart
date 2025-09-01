import 'dart:convert';

List<Agencias> agenciasFromJson(String str) =>
    List<Agencias>.from(json.decode(str).map((x) => Agencias.fromJson(x)));

String agenciasToJson(List<Agencias> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class Agencias {
  String codigo;
  String nombre;
  String nombreBase;
  EstadoAgencia estado;
  String idAgencia;

  Agencias({
    required this.codigo,
    required this.nombre,
    required this.nombreBase,
    required this.estado,
    required this.idAgencia,
  });

  factory Agencias.fromJson(Map<String, dynamic> json) => Agencias(
    codigo: json["Codigo"],
    nombre: json["Nombre"],
    nombreBase: json["NombreBase"],
    estado: estadoValues.map[json["Estado"]]!,
    idAgencia: json["id_agencia"],
  );

  Map<String, dynamic> toJson() => {
    "Codigo": codigo,
    "Nombre": nombre,
    "NombreBase": nombreBase,
    "Estado": estadoValues.reverse[estado],
    "id_agencia": idAgencia,
  };
}

enum EstadoAgencia { A }

final estadoValues = EnumValues({"A": EstadoAgencia.A});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
