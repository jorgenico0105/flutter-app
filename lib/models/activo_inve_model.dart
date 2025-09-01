// To parse this JSON data, do
//
//     final activoInventariadoResponse = activoInventariadoResponseFromJson(jsonString);

import 'dart:convert';

ActivoInventariadoResponse activoInventariadoResponseFromJson(String str) =>
    ActivoInventariadoResponse.fromJson(json.decode(str));

String activoInventariadoResponseToJson(ActivoInventariadoResponse data) =>
    json.encode(data.toJson());

class ActivoInventariadoResponse {
  int? idInv;
  int? idActivo;
  String? comment;
  bool? changeState;
  String? qrId;
  String? id;

  ActivoInventariadoResponse({
    this.idInv,
    this.idActivo,
    this.comment,
    this.changeState,
    this.qrId,
    this.id,
  });

  factory ActivoInventariadoResponse.fromJson(Map<String, dynamic> json) =>
      ActivoInventariadoResponse(
        idInv: json["id_inv"],
        idActivo: json["id_activo"],
        comment: json["comment"],
        changeState: json["change_state"],
        qrId: json["qr_id"],
        id: json["id"],
      );

  Map<String, dynamic> toJson() => {
    "id_inv": idInv,
    "id_activo": idActivo,
    "comment": comment,
    "change_state": changeState,
    "qr_id": qrId,
    "id": id,
  };
}

class ActivoInventarioForm {
  final int? idInv;
  final int? idActivo;
  final String? comment;
  final bool? changeState;
  final bool? isLost;
  final String? qrId;
  ActivoInventarioForm({
    this.idInv,
    this.idActivo,
    this.comment,
    this.isLost,
    this.changeState,
    this.qrId,
  });
  Map<String, dynamic> toJson() => {
    "id_inv": idInv,
    "id_activo": idActivo,
    "comment": comment,
    "is_lost": isLost,
    "change_state": changeState,
    "qr_id": qrId,
  };
  ActivoInventarioForm copyWith({
    int? idInv,
    int? idActivo,
    String? comment,
    bool? isLost,
    bool? changeState,
    String? qrId,
  }) {
    return ActivoInventarioForm(
      idInv: idInv ?? this.idInv,
      idActivo: idActivo ?? this.idActivo,
      comment: comment ?? this.comment,
      changeState: changeState ?? this.changeState,
      isLost: isLost ?? this.isLost,
      qrId: qrId ?? this.qrId,
    );
  }
}
