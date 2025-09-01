// To parse this JSON data, do
//
//     final UsuariosResponse = UsuariosResponseFromJson(jsonString);

import 'dart:convert';

List<UsuariosResponse> usuariosResponseFromJson(String str) =>
    List<UsuariosResponse>.from(
      json.decode(str).map((x) => UsuariosResponse.fromJson(x)),
    );

String usuariosResponseToJson(List<UsuariosResponse> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

class UsuariosResponse {
  String? eId;
  String? eCodigo;
  String? eCedRuc;
  String? eNombre1;
  String? eNombre2;
  String? eApellido1;
  String? eApellido2;
  String? eEmail;
  String? eCelular;
  String? eeId;
  String? eeIdEmpleado;
  String? eeIdEmpresa;
  dynamic eeCodigoCargo;
  dynamic eeCodigoGrupo;
  String? e2Id;
  String? e2IdCorporacion;
  String? e2Nombre;
  String? e2Descripcion;
  String? e2Ruc;
  dynamic e2Ciiu;
  String? e2IdAgencia;
  DateTime? e2Creado;
  DateTime? e2Modificado;

  UsuariosResponse({
    this.eId,
    this.eCodigo,
    this.eCedRuc,
    this.eNombre1,
    this.eNombre2,
    this.eApellido1,
    this.eApellido2,
    this.eEmail,
    this.eCelular,
    this.eeId,
    this.eeIdEmpleado,
    this.eeIdEmpresa,
    this.eeCodigoCargo,
    this.eeCodigoGrupo,
    this.e2Id,
    this.e2IdCorporacion,
    this.e2Nombre,
    this.e2Descripcion,
    this.e2Ruc,
    this.e2Ciiu,
    this.e2IdAgencia,
    this.e2Creado,
    this.e2Modificado,
  });

  factory UsuariosResponse.fromJson(Map<String, dynamic> json) =>
      UsuariosResponse(
        eId: json["e_id"],
        eCodigo: json["e_codigo"],
        eCedRuc: json["e_ced_ruc"],
        eNombre1: json["e_nombre_1"],
        eNombre2: json["e_nombre_2"],
        eApellido1: json["e_apellido_1"],
        eApellido2: json["e_apellido_2"],
        eEmail: json["e_email"],
        eCelular: json["e_celular"],
        eeId: json["ee_id"],
        eeIdEmpleado: json["ee_id_empleado"],
        eeIdEmpresa: json["ee_id_empresa"],
        eeCodigoCargo: json["ee_codigo_cargo"],
        eeCodigoGrupo: json["ee_codigo_grupo"],
        e2Id: json["e2_id"],
        e2IdCorporacion: json["e2_id_corporacion"],
        e2Nombre: json["e2_nombre"],
        e2Descripcion: json["e2_descripcion"],
        e2Ruc: json["e2_ruc"],
        e2Ciiu: json["e2_ciiu"],
        e2IdAgencia: json["e2_id_agencia"],
        e2Creado: DateTime.parse(json["e2_creado"]),
        e2Modificado: DateTime.parse(json["e2_modificado"]),
      );

  Map<String, dynamic> toJson() => {
    "e_id": eId,
    "e_codigo": eCodigo,
    "e_ced_ruc": eCedRuc,
    "e_nombre_1": eNombre1,
    "e_nombre_2": eNombre2,
    "e_apellido_1": eApellido1,
    "e_apellido_2": eApellido2,
    "e_email": eEmail,
    "e_celular": eCelular,
    "ee_id": eeId,
    "ee_id_empleado": eeIdEmpleado,
    "ee_id_empresa": eeIdEmpresa,
    "ee_codigo_cargo": eeCodigoCargo,
    "ee_codigo_grupo": eeCodigoGrupo,
    "e2_id": e2Id,
    "e2_id_corporacion": e2IdCorporacion,
    "e2_nombre": e2Nombre,
    "e2_descripcion": e2Descripcion,
    "e2_ruc": e2Ruc,
    "e2_ciiu": e2Ciiu,
    "e2_id_agencia": e2IdAgencia,
    "e2_creado": e2Creado!.toIso8601String(),
    "e2_modificado": e2Modificado!.toIso8601String(),
  };
}
