// To parse this JSON data, do
//
//     final inventarioListRes = inventarioListResFromJson(jsonString);

import 'dart:convert';

List<InventarioListRes> inventarioListResFromJson(String str) =>
    List<InventarioListRes>.from(
      json.decode(str).map((x) => InventarioListRes.fromJson(x)),
    );

String inventarioListResToJson(List<InventarioListRes> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class InventarioListRes {
  String? id;
  String? agencia;
  String? initiatedBy;
  DateTime? initiatedAt;
  dynamic finishedAt;
  String? estado;
  List<Detalle>? detalles;

  InventarioListRes({
    this.id,
    this.agencia,
    this.initiatedBy,
    this.initiatedAt,
    this.finishedAt,
    this.estado,
    this.detalles,
  });

  factory InventarioListRes.fromJson(Map<String, dynamic> json) =>
      InventarioListRes(
        id: json["id"],
        agencia: json["agencia"],
        initiatedBy: json["initiatedBy"],
        estado: json["estado"],
        initiatedAt: DateTime.parse(json["initiatedAt"]),
        finishedAt: json["finishedAt"],
        detalles: List<Detalle>.from(
          json["detalles"].map((x) => Detalle.fromJson(x)),
        ),
      );

  Map<String, dynamic> toJson() => {
    "id": id,
    "agencia": agencia,
    "estado": estado,
    "initiatedBy": initiatedBy,
    "initiatedAt": initiatedAt!.toIso8601String(),
    "finishedAt": finishedAt,
    "detalles": List<dynamic>.from(detalles!.map((x) => x.toJson())),
  };
}

class Detalle {
  String? id;
  String? idInv;
  String? idActivo;
  String? comment;
  bool? changeState;
  String? qrId;

  Detalle({
    this.id,
    this.idInv,
    this.idActivo,
    this.comment,
    this.changeState,
    this.qrId,
  });

  factory Detalle.fromJson(Map<String, dynamic> json) => Detalle(
    id: json["id"],
    idInv: json["id_inv"],
    idActivo: json["id_activo"],
    comment: json["comment"],
    changeState: json["change_state"],
    qrId: json["qr_id"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "id_inv": idInv,
    "id_activo": idActivo,
    "comment": comment,
    "change_state": changeState,
    "qr_id": qrId,
  };
}
