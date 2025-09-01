import 'package:app_inventario/common/configs/enviroments/enviroments.dart';
import 'dart:convert';

class CredencialesModel {
  CredencialesModel({
    required this.codigo,
    required this.clave,
    required this.empresa,
    this.aplicacion = Environment.app,
  });

  String codigo;
  String clave;
  String aplicacion;
  String empresa;

  Map<String, dynamic> toJson() => {
    "codigo": codigo,
    "clave": clave,
    "aplicacion": aplicacion,
    "empresa": empresa,
  };
  CredencialesModel copyWith({
    String? codigo,
    String? clave,
    String? empresa,
  }) => CredencialesModel(
    codigo: codigo ?? this.codigo,
    clave: clave ?? this.clave,
    empresa: empresa ?? this.empresa,
  );
}

LoginResponse loginResponseFromJson(String str) =>
    LoginResponse.fromJson(json.decode(str));

String loginResponseToJson(LoginResponse data) => json.encode(data.toJson());

class LoginResponse {
  LoginResponse({
    this.success = true,
    required this.user,
    this.accessToken,
    required this.tokenType,
  });

  Usuario user;
  String? accessToken;
  String tokenType;
  bool success;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    user: Usuario.fromJson(json["user"]),
    accessToken: json["accessToken"],
    tokenType: json["tokenType"],
  );

  Map<String, dynamic> toJson() => {
    "user": user.toJson(),
    "accessToken": accessToken,
    "tokenType": tokenType,
  };
}

class Usuario {
  int id;
  String nombreUsuario;
  String correo;
  String estado;
  String codigo;
  List<RolUsuario> rolUsuario;

  Usuario({
    required this.id,
    required this.nombreUsuario,
    required this.correo,
    required this.estado,
    required this.codigo,
    required this.rolUsuario,
  });
  Usuario copyWith({
    int? id,
    String? nombreUsuario,
    String? correo,
    String? estado,
    String? codigo,
    List<RolUsuario>? rolUsuario,
  }) {
    return Usuario(
      id: id ?? this.id,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      correo: correo ?? this.correo,
      estado: estado ?? this.estado,
      codigo: codigo ?? this.codigo,
      rolUsuario: rolUsuario ?? this.rolUsuario,
    );
  }

  factory Usuario.fromJson(Map<String, dynamic> json) => Usuario(
    id: json["id"],
    nombreUsuario: json["nombre_usuario"],
    correo: json["correo"],
    estado: json["estado"],
    codigo: json["codigo"],
    rolUsuario: List<RolUsuario>.from(
      json["rolUsuario"].map((x) => RolUsuario.fromJson(x)),
    ),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "nombre_usuario": nombreUsuario,
    "correo": correo,
    "estado": estado,
    "codigo": codigo,
    "rolUsuario": List<dynamic>.from(rolUsuario.map((x) => x.toJson())),
  };
}

class RolUsuario {
  int id;
  int idUsuario;
  int idRol;
  Rol rol;

  RolUsuario({
    required this.id,
    required this.idUsuario,
    required this.idRol,
    required this.rol,
  });

  factory RolUsuario.fromJson(Map<String, dynamic> json) => RolUsuario(
    id: json["id"],
    idUsuario: json["id_usuario"],
    idRol: json["id_rol"],
    rol: Rol.fromJson(json["rol"]),
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "id_usuario": idUsuario,
    "id_rol": idRol,
    "rol": rol.toJson(),
  };
}

class Rol {
  int id;
  String nombre;
  String descripcion;
  dynamic idAplicacion;
  dynamic codigoRolAplicacion;

  Rol({
    required this.id,
    required this.nombre,
    required this.descripcion,
    required this.idAplicacion,
    required this.codigoRolAplicacion,
  });

  factory Rol.fromJson(Map<String, dynamic> json) => Rol(
    id: json["id"],
    nombre: json["nombre"],
    descripcion: json["descripcion"],
    idAplicacion: json["id_aplicacion"],
    codigoRolAplicacion: json["codigo_rol_aplicacion"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "nombre": nombre,
    "descripcion": descripcion,
    "id_aplicacion": idAplicacion,
    "codigo_rol_aplicacion": codigoRolAplicacion,
  };
}

class GeneralPreferencesModel {
  GeneralPreferencesModel({
    required this.isLogged,
    required this.accessToken,
    required this.statusService,
  });

  bool isLogged;
  String accessToken;
  String statusService = 'Iniciar Servicio';

  GeneralPreferencesModel copyWith({
    bool? isLogged,
    String? accessToken,
    String? statusService,
  }) => GeneralPreferencesModel(
    isLogged: isLogged ?? this.isLogged,
    accessToken: accessToken ?? this.accessToken,
    statusService: statusService ?? this.statusService,
  );

  factory GeneralPreferencesModel.fromJson(Map<String, dynamic> json) =>
      GeneralPreferencesModel(
        isLogged: json["isLogged"],
        accessToken: json["accessToken"],
        statusService: json["statusService"] ?? 'Iniciar Servicio',
      );

  Map<String, dynamic> toJson() => {
    "isLogged": isLogged,
    "accessToken": accessToken,
  };
}

class Cuenta {
  final String id;
  final String nombre;

  Cuenta({required this.id, required this.nombre});
}
