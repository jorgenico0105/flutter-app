import 'dart:convert';

PostInvResponse postInvResponseFromJson(String str) =>
    PostInvResponse.fromJson(json.decode(str));

String postInvResponseToJson(PostInvResponse data) =>
    json.encode(data.toJson());

class PostInvResponse {
  String msg;
  Data data;

  PostInvResponse({required this.msg, required this.data});

  factory PostInvResponse.fromJson(Map<String, dynamic> json) =>
      PostInvResponse(msg: json["msg"], data: Data.fromJson(json["data"]));

  Map<String, dynamic> toJson() => {"msg": msg, "data": data.toJson()};
}

class Data {
  String agencia;
  String initiatedBy;
  String estado;
  dynamic finishedAt;
  String id;

  Data({
    required this.agencia,
    required this.initiatedBy,
    required this.estado,
    required this.finishedAt,
    required this.id,
  });

  factory Data.fromJson(Map<String, dynamic> json) => Data(
    agencia: json["agencia"],
    initiatedBy: json["initiatedBy"],
    estado: json["estado"],
    finishedAt: json["finishedAt"],
    id: json["id"],
  );

  Map<String, dynamic> toJson() => {
    "agencia": agencia,
    "initiatedBy": initiatedBy,
    "estado": estado,
    "finishedAt": finishedAt,
    "id": id,
  };
}

FinInventarioResponse finInventarioResponseFromJson(String str) =>
    FinInventarioResponse.fromJson(json.decode(str));

String finInventarioResponseToJson(FinInventarioResponse data) =>
    json.encode(data.toJson());

class FinInventarioResponse {
  String? msg;
  Inventario? inventario;

  FinInventarioResponse({this.msg, this.inventario});

  factory FinInventarioResponse.fromJson(Map<String, dynamic> json) =>
      FinInventarioResponse(
        msg: json["msg"],
        inventario: Inventario.fromJson(json["inventario"]),
      );

  Map<String, dynamic> toJson() => {
    "msg": msg,
    "inventario": inventario!.toJson(),
  };
}

class Inventario {
  String? id;
  String? agencia;
  String? initiatedBy;
  DateTime? initiatedAt;
  DateTime? finishedAt;
  String? estado;
  String? empresa;

  Inventario({
    this.id,
    this.agencia,
    this.initiatedBy,
    this.initiatedAt,
    this.finishedAt,
    this.estado,
    this.empresa,
  });

  factory Inventario.fromJson(Map<String, dynamic> json) => Inventario(
    id: json["id"],
    agencia: json["agencia"],
    initiatedBy: json["initiatedBy"],
    initiatedAt: DateTime.parse(json["initiatedAt"]),
    finishedAt: DateTime.parse(json["finishedAt"]),
    estado: json["estado"],
    empresa: json["empresa"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "agencia": agencia,
    "initiatedBy": initiatedBy,
    "initiatedAt": initiatedAt!.toIso8601String(),
    "finishedAt": finishedAt!.toIso8601String(),
    "estado": estado,
    "empresa": empresa,
  };
}
