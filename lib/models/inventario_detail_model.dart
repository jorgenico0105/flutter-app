// To parse this JSON data, do
//
//     final inventarioRes = inventarioResFromJson(jsonString);

import 'dart:convert';

InventarioRes inventarioResFromJson(String str) =>
    InventarioRes.fromJson(json.decode(str));

String inventarioResToJson(InventarioRes data) => json.encode(data.toJson());

class InventarioRes {
  String invId;
  String invAgencia;
  DateTime invInitiatedAt;
  String invInitiatedBy;
  String invEstado;
  List<Activo> activos;

  InventarioRes({
    required this.invId,
    required this.invAgencia,
    required this.invInitiatedAt,
    required this.invEstado,
    required this.invInitiatedBy,
    required this.activos,
  });

  factory InventarioRes.fromJson(Map<String, dynamic> json) => InventarioRes(
    invId: json["inv_id"],
    invAgencia: json["inv_agencia"],
    invEstado: json["inv_estado"],
    invInitiatedAt: DateTime.parse(json["inv_initiated_at"]),
    invInitiatedBy: json["inv_initiated_by"],
    activos: List<Activo>.from(json["activos"].map((x) => Activo.fromJson(x))),
  );

  Map<String, dynamic> toJson() => {
    "inv_id": invId,
    "inv_agencia": invAgencia,
    "inv_estado": invEstado,
    "inv_initiated_at": invInitiatedAt.toIso8601String(),
    "inv_initiated_by": invInitiatedBy,
    "activos": List<dynamic>.from(activos.map((x) => x.toJson())),
  };
}

class Activo {
  String ivdId;
  String ivdComment;
  int ivdChangeState;
  String aId;
  String aCodContabilidad;
  String aName;
  String aUserCustodio;
  String aEstadoUso;
  String aCantidad;

  Activo({
    required this.ivdId,
    required this.ivdComment,
    required this.ivdChangeState,
    required this.aId,
    required this.aCodContabilidad,
    required this.aName,
    required this.aUserCustodio,
    required this.aEstadoUso,
    required this.aCantidad,
  });

  factory Activo.fromJson(Map<String, dynamic> json) => Activo(
    ivdId: json["ivd_id"],
    ivdComment: json["ivd_comment"],
    ivdChangeState: json["ivd_change_state"],
    aId: json["a_id"],
    aCodContabilidad: json["a_cod_contabilidad"],
    aName: json["a_name"],
    aUserCustodio: json["a_user_custodio"],
    aEstadoUso: json["a_estado_uso"],
    aCantidad: json["a_cantidad"],
  );

  Map<String, dynamic> toJson() => {
    "ivd_id": ivdId,
    "ivd_comment": ivdComment,
    "ivd_change_state": ivdChangeState,
    "a_id": aId,
    "a_cod_contabilidad": aCodContabilidad,
    "a_name": aName,
    "a_user_custodio": aUserCustodio,
    "a_estado_uso": aEstadoUso,
    "a_cantidad": aCantidad,
  };
}

class InventarioFormModel {
  final String? agencia;
  final String? initiatedBy;

  InventarioFormModel({this.agencia, this.initiatedBy});

  Map<String, dynamic> toJson() => {
    "agencia": agencia,
    "initiated_by": initiatedBy,
  };

  InventarioFormModel copyWith({String? agencia, String? initiatedBy}) {
    return InventarioFormModel(
      agencia: agencia ?? this.agencia,
      initiatedBy: initiatedBy ?? this.initiatedBy,
    );
  }
}
