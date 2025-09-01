// To parse this JSON data, do
//
//     final ActivosListResponse = welcomeFromJson(jsonString);

import 'dart:convert';

List<ActivosListResponse> activosListResponseFromJson(String str) =>
    List<ActivosListResponse>.from(
      json.decode(str).map((x) => ActivosListResponse.fromJson(x)),
    );

String activosListResponseToJson(List<ActivosListResponse> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class ActivosListResponse {
  String? id;
  DateTime? dateAdquirido;
  String? codContabilidad;
  String? name;
  String? costo;
  String? userCustodio;
  String? urlImg;
  Estado? estado;
  String? movProveedor;
  String? cuenta;
  String? createdBy;
  int? isComputer;
  int? isDesktop;
  String? ocsId;
  String? idAgencia;
  EstadoUso? estadoUso;
  String? cantidad;
  Categoria? categoria;
  Departamento? departamento;

  ActivosListResponse({
    this.id,
    this.dateAdquirido,
    this.codContabilidad,
    this.name,
    this.costo,
    this.userCustodio,
    this.urlImg,
    this.estado,
    this.movProveedor,
    this.cuenta,
    this.createdBy,
    this.isComputer,
    this.isDesktop,
    this.ocsId,
    this.idAgencia,
    this.estadoUso,
    this.cantidad,
    this.categoria,
    this.departamento,
  });

  factory ActivosListResponse.fromJson(Map<String, dynamic> json) =>
      ActivosListResponse(
        id: json["id"],
        dateAdquirido: DateTime.parse(json["dateAdquirido"]),
        codContabilidad: json["codContabilidad"],
        name: json["name"],
        costo: json["costo"],
        userCustodio: json["userCustodio"],
        urlImg: json["urlImg"],
        estado: estadoValues.map[json["estado"]],
        movProveedor: json["movProveedor"],
        cuenta: json["cuenta"],
        createdBy: json["createdBy"],
        isComputer: json["isComputer"],
        isDesktop: json["isDesktop"],
        ocsId: json["ocsId"],
        idAgencia: json["idAgencia"],
        estadoUso: estadoUsoValues.map[json["estadoUso"]],
        cantidad: json["cantidad"],
        categoria: Categoria.fromJson(json["categoria"]),
        departamento: Departamento.fromJson(json["departamento"]),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "dateAdquirido":
        "${dateAdquirido!.year.toString().padLeft(4, '0')}-${dateAdquirido!.month.toString().padLeft(2, '0')}-${dateAdquirido!.day.toString().padLeft(2, '0')}",
    "codContabilidad": codContabilidad,
    "name": name,
    "costo": costo,
    "userCustodio": userCustodio,
    "urlImg": urlImg,
    "estado": estadoValues.reverse[estado],
    "movProveedor": movProveedor,
    "cuenta": cuenta,
    "createdBy": createdBy,
    "isComputer": isComputer,
    "isDesktop": isDesktop,
    "ocsId": ocsId,
    "idAgencia": idAgencia,
    "estadoUso": estadoUsoValues.reverse[estadoUso],
    "cantidad": cantidad,
    "categoria": categoria!.toJson(),
    "departamento": departamento!.toJson(),
  };
}

class Categoria {
  String? id;
  String? category;
  String? description;
  dynamic createdAt;
  String? createdBy;

  Categoria({
    this.id,
    this.category,
    this.description,
    this.createdAt,
    this.createdBy,
  });

  factory Categoria.fromJson(Map<String, dynamic> json) => Categoria(
    id: json["id"],
    category: json["category"],
    description: json["description"],
    createdAt: json["createdAt"],
    createdBy: json["createdBy"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "category": category,
    "description": description,
    "createdAt": createdAt,
    "createdBy": createdBy,
  };
}

class Departamento {
  String? id;
  Name? name;
  DateTime? createdAt;
  String? createdBy;

  Departamento({this.id, this.name, this.createdAt, this.createdBy});

  factory Departamento.fromJson(Map<String, dynamic> json) => Departamento(
    id: json["id"],
    name: nameValues.map[json["name"]],
    createdAt: DateTime.parse(json["createdAt"]),
    createdBy: json["createdBy"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": nameValues.reverse[name],
    "createdAt": createdAt!.toIso8601String(),
    "createdBy": createdBy,
  };
}

enum Name {
  ADMINISTRATIVO,
  BODEGA_PROD_TERMINAD,
  FACTURACION,
  SUPERVISOR,
  VENTAS,
}

final nameValues = EnumValues({
  "ADMINISTRATIVO": Name.ADMINISTRATIVO,
  "BODEGA PROD.TERMINAD": Name.BODEGA_PROD_TERMINAD,
  "FACTURACION": Name.FACTURACION,
  "SUPERVISOR": Name.SUPERVISOR,
  "VENTAS": Name.VENTAS,
});

enum Estado { A }

final estadoValues = EnumValues({"A": Estado.A});

enum EstadoUso { E, R }

final estadoUsoValues = EnumValues({"E": EstadoUso.E, "R": EstadoUso.R});

class EnumValues<T> {
  Map<String, T> map;
  late Map<T, String> reverseMap;

  EnumValues(this.map);

  Map<T, String> get reverse {
    reverseMap = map.map((k, v) => MapEntry(v, k));
    return reverseMap;
  }
}
