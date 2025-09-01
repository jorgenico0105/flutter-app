import 'dart:convert';

ActivoResponse activoResponseFromJson(String str) =>
    ActivoResponse.fromJson(json.decode(str));

String activoResponseToJson(ActivoResponse data) => json.encode(data.toJson());

class ActivoResponse {
  String? id;
  DateTime? dateAdquirido;
  String? codContabilidad;
  String? name;
  String? costo;
  String? userCustodio;
  String? urlImg;
  String? estado;
  String? movProveedor;
  String? cuenta;
  String? createdBy;
  int? isComputer;
  int? isDesktop;
  String? ocsId;
  String? idAgencia;
  String? estadoUso;
  String? cantidad;
  Categoria? categoria;
  Departamento? departamento;
  Custodio? custodio;
  List<Especificacione>? especificaciones;

  ActivoResponse({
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
    this.custodio,
    this.especificaciones,
  });

  factory ActivoResponse.fromJson(Map<String, dynamic> json) => ActivoResponse(
    id: json["id"],
    dateAdquirido: json["dateAdquirido"] != null
        ? DateTime.parse(json["dateAdquirido"])
        : null,
    codContabilidad: json["codContabilidad"],
    name: json["name"],
    costo: json["costo"],
    userCustodio: json["userCustodio"],
    urlImg: json["urlImg"],
    estado: json["estado"],
    movProveedor: json["movProveedor"],
    cuenta: json["cuenta"],
    createdBy: json["createdBy"],
    isComputer: json["isComputer"],
    isDesktop: json["isDesktop"],
    ocsId: json["ocsId"],
    idAgencia: json["idAgencia"],
    estadoUso: json["estadoUso"],
    cantidad: json["cantidad"],
    categoria: json["categoria"] != null
        ? Categoria.fromJson(json["categoria"])
        : null,
    departamento: json["departamento"] != null
        ? Departamento.fromJson(json["departamento"])
        : null,
    custodio: json["custodio"] != null
        ? Custodio.fromJson(json["custodio"])
        : null,
    especificaciones: json["especificaciones"] != null
        ? List<Especificacione>.from(
            json["especificaciones"].map((x) => Especificacione.fromJson(x)),
          )
        : null,
  );

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{
      "id": id,
      "dateAdquirido": dateAdquirido != null
          ? "${dateAdquirido!.year.toString().padLeft(4, '0')}-${dateAdquirido!.month.toString().padLeft(2, '0')}-${dateAdquirido!.day.toString().padLeft(2, '0')}"
          : null,
      "codContabilidad": codContabilidad,
      "name": name,
      "costo": costo,
      "userCustodio": userCustodio,
      "urlImg": urlImg,
      "estado": estado,
      "movProveedor": movProveedor,
      "cuenta": cuenta,
      "createdBy": createdBy,
      "isComputer": isComputer,
      "isDesktop": isDesktop,
      "ocsId": ocsId,
      "idAgencia": idAgencia,
      "estadoUso": estadoUso,
      "cantidad": cantidad,
      "categoria": categoria?.toJson(),
      "departamento": departamento?.toJson(),
      "custodio": custodio?.toJson(),
    };
    if (especificaciones != null) {
      map["especificaciones"] = especificaciones!
          .map((x) => x.toJson())
          .toList();
    }

    return map;
  }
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

class Custodio {
  int? id;
  String? codigo;
  String? cedRuc;
  String? nombre1;
  String? nombre2;
  String? apellido1;
  String? apellido2;
  String? email;
  String? celular;

  Custodio({
    this.id,
    this.codigo,
    this.cedRuc,
    this.nombre1,
    this.nombre2,
    this.apellido1,
    this.apellido2,
    this.email,
    this.celular,
  });

  factory Custodio.fromJson(Map<String, dynamic> json) => Custodio(
    id: json["id"],
    codigo: json["codigo"],
    cedRuc: json["ced_ruc"],
    nombre1: json["nombre_1"],
    nombre2: json["nombre_2"],
    apellido1: json["apellido_1"],
    apellido2: json["apellido_2"],
    email: json["email"],
    celular: json["celular"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "codigo": codigo,
    "ced_ruc": cedRuc,
    "nombre_1": nombre1,
    "nombre_2": nombre2,
    "apellido_1": apellido1,
    "apellido_2": apellido2,
    "email": email,
    "celular": celular,
  };
}

class Departamento {
  String? id;
  String? name;
  DateTime? createdAt;
  String? createdBy;

  Departamento({this.id, this.name, this.createdAt, this.createdBy});

  factory Departamento.fromJson(Map<String, dynamic> json) => Departamento(
    id: json["id"],
    name: json["name"],
    createdAt: json["createdAt"] != null
        ? DateTime.parse(json["createdAt"])
        : null,
    createdBy: json["createdBy"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "name": name,
    "createdAt": createdAt?.toIso8601String(),
    "createdBy": createdBy,
  };
}

class Especificacione {
  int? id;
  String? deviceId;
  String? name;
  String? workgroup;
  dynamic userdomain;
  String? osname;
  String? osversion;
  dynamic oscomments;
  String? processort;
  int? processors;
  int? processorn;
  int? memory;
  int? swap;
  String? ipaddr;
  String? dns;
  String? defaultGateway;
  dynamic etime;
  DateTime? lastdate;
  DateTime? lastcome;
  String? quality;
  String? fidelity;
  String? userId;
  int? type;
  dynamic description;
  dynamic winCompany;
  String? winOwner;
  String? winProdId;
  String? winProdKey;
  String? userAgent;
  String? checksum;
  int? sstate;
  String? ipsrc;
  String? uuid;
  String? arch;
  int? categoryId;
  dynamic archive;
  List<Monitor>? monitors;
  List<Memory>? memories;
  Bios? bios;
  List<ProcessorsRel>? processorsRel;
  List<Storage>? storages;
  List<Input>? inputs;

  Especificacione({
    this.id,
    this.deviceId,
    this.name,
    this.workgroup,
    this.userdomain,
    this.osname,
    this.osversion,
    this.oscomments,
    this.processort,
    this.processors,
    this.processorn,
    this.memory,
    this.swap,
    this.ipaddr,
    this.dns,
    this.defaultGateway,
    this.etime,
    this.lastdate,
    this.lastcome,
    this.quality,
    this.fidelity,
    this.userId,
    this.type,
    this.description,
    this.winCompany,
    this.winOwner,
    this.winProdId,
    this.winProdKey,
    this.userAgent,
    this.checksum,
    this.sstate,
    this.ipsrc,
    this.uuid,
    this.arch,
    this.categoryId,
    this.archive,
    this.monitors,
    this.memories,
    this.bios,
    this.processorsRel,
    this.storages,
    this.inputs,
  });

  factory Especificacione.fromJson(
    Map<String, dynamic> json,
  ) => Especificacione(
    id: json["id"],
    deviceId: json["deviceId"],
    name: json["name"],
    workgroup: json["workgroup"],
    userdomain: json["userdomain"],
    osname: json["osname"],
    osversion: json["osversion"],
    oscomments: json["oscomments"],
    processort: json["processort"],
    processors: json["processors"],
    processorn: json["processorn"],
    memory: json["memory"],
    swap: json["swap"],
    ipaddr: json["ipaddr"],
    dns: json["dns"],
    defaultGateway: json["defaultGateway"],
    etime: json["etime"],
    lastdate: json["lastdate"] != null
        ? DateTime.parse(json["lastdate"])
        : null,
    lastcome: json["lastcome"] != null
        ? DateTime.parse(json["lastcome"])
        : null,
    quality: json["quality"],
    fidelity: json["fidelity"],
    userId: json["userId"],
    type: json["type"],
    description: json["description"],
    winCompany: json["winCompany"],
    winOwner: json["winOwner"],
    winProdId: json["winProdId"],
    winProdKey: json["winProdKey"],
    userAgent: json["userAgent"],
    checksum: json["checksum"],
    sstate: json["sstate"],
    ipsrc: json["ipsrc"],
    uuid: json["uuid"],
    arch: json["arch"],
    categoryId: json["categoryId"],
    archive: json["archive"],
    monitors: json["monitors"] != null
        ? List<Monitor>.from(json["monitors"].map((x) => Monitor.fromJson(x)))
        : null,
    memories: json["memories"] != null
        ? List<Memory>.from(json["memories"].map((x) => Memory.fromJson(x)))
        : null,
    bios: json["bios"] != null ? Bios.fromJson(json["bios"]) : null,
    processorsRel: json["processorsRel"] != null
        ? List<ProcessorsRel>.from(
            json["processorsRel"].map((x) => ProcessorsRel.fromJson(x)),
          )
        : null,
    storages: json["storages"] != null
        ? List<Storage>.from(json["storages"].map((x) => Storage.fromJson(x)))
        : null,
    inputs: json["inputs"] != null
        ? List<Input>.from(json["inputs"].map((x) => Input.fromJson(x)))
        : null,
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "deviceId": deviceId,
    "name": name,
    "workgroup": workgroup,
    "userdomain": userdomain,
    "osname": osname,
    "osversion": osversion,
    "oscomments": oscomments,
    "processort": processort,
    "processors": processors,
    "processorn": processorn,
    "memory": memory,
    "swap": swap,
    "ipaddr": ipaddr,
    "dns": dns,
    "defaultGateway": defaultGateway,
    "etime": etime,
    "lastdate": lastdate?.toIso8601String(),
    "lastcome": lastcome?.toIso8601String(),
    "quality": quality,
    "fidelity": fidelity,
    "userId": userId,
    "type": type,
    "description": description,
    "winCompany": winCompany,
    "winOwner": winOwner,
    "winProdId": winProdId,
    "winProdKey": winProdKey,
    "userAgent": userAgent,
    "checksum": checksum,
    "sstate": sstate,
    "ipsrc": ipsrc,
    "uuid": uuid,
    "arch": arch,
    "categoryId": categoryId,
    "archive": archive,
    "monitors": monitors != null
        ? List<dynamic>.from(monitors!.map((x) => x.toJson()))
        : null,
    "memories": memories != null
        ? List<dynamic>.from(memories!.map((x) => x.toJson()))
        : null,
    "bios": bios?.toJson(),
    "processorsRel": processorsRel != null
        ? List<dynamic>.from(processorsRel!.map((x) => x.toJson()))
        : null,
    "storages": storages != null
        ? List<dynamic>.from(storages!.map((x) => x.toJson()))
        : null,
    "inputs": inputs != null
        ? List<dynamic>.from(inputs!.map((x) => x.toJson()))
        : null,
  };
}

class Bios {
  int? hardwareId;
  String? sManufacturer;
  String? sModel;
  String? ssn;
  String? type;
  String? bManufacturer;
  String? bVersion;
  String? bDate;
  String? assetTag;
  String? mManufacturer;
  String? mModel;
  String? msn;

  Bios({
    this.hardwareId,
    this.sManufacturer,
    this.sModel,
    this.ssn,
    this.type,
    this.bManufacturer,
    this.bVersion,
    this.bDate,
    this.assetTag,
    this.mManufacturer,
    this.mModel,
    this.msn,
  });

  factory Bios.fromJson(Map<String, dynamic> json) => Bios(
    hardwareId: json["hardwareId"],
    sManufacturer: json["sManufacturer"],
    sModel: json["sModel"],
    ssn: json["ssn"],
    type: json["type"],
    bManufacturer: json["bManufacturer"],
    bVersion: json["bVersion"],
    bDate: json["bDate"],
    assetTag: json["assetTag"],
    mManufacturer: json["mManufacturer"],
    mModel: json["mModel"],
    msn: json["msn"],
  );

  Map<String, dynamic> toJson() => {
    "hardwareId": hardwareId,
    "sManufacturer": sManufacturer,
    "sModel": sModel,
    "ssn": ssn,
    "type": type,
    "bManufacturer": bManufacturer,
    "bVersion": bVersion,
    "bDate": bDate,
    "assetTag": assetTag,
    "mManufacturer": mManufacturer,
    "mModel": mModel,
    "msn": msn,
  };
}

class Input {
  int? id;
  String? type;
  String? manufacturer;
  String? caption;
  String? description;
  String? inputInterface;
  String? pointType;

  Input({
    this.id,
    this.type,
    this.manufacturer,
    this.caption,
    this.description,
    this.inputInterface,
    this.pointType,
  });

  factory Input.fromJson(Map<String, dynamic> json) => Input(
    id: json["id"],
    type: json["type"],
    manufacturer: json["manufacturer"],
    caption: json["caption"],
    description: json["description"],
    inputInterface: json["interface"],
    pointType: json["pointType"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "type": type,
    "manufacturer": manufacturer,
    "caption": caption,
    "description": description,
    "interface": inputInterface,
    "pointType": pointType,
  };
}

class Memory {
  int? id;
  String? caption;
  String? description;
  int? capacity;
  String? purpose;
  String? type;
  String? speed;
  int? numslots;
  String? serialnumber;

  Memory({
    this.id,
    this.caption,
    this.description,
    this.capacity,
    this.purpose,
    this.type,
    this.speed,
    this.numslots,
    this.serialnumber,
  });

  factory Memory.fromJson(Map<String, dynamic> json) => Memory(
    id: json["id"],
    caption: json["caption"],
    description: json["description"],
    capacity: json["capacity"],
    purpose: json["purpose"],
    type: json["type"],
    speed: json["speed"],
    numslots: json["numslots"],
    serialnumber: json["serialnumber"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "caption": caption,
    "description": description,
    "capacity": capacity,
    "purpose": purpose,
    "type": type,
    "speed": speed,
    "numslots": numslots,
    "serialnumber": serialnumber,
  };
}

class Monitor {
  int? id;
  String? manufacturer;
  String? caption;
  String? description;
  String? type;
  String? serial;

  Monitor({
    this.id,
    this.manufacturer,
    this.caption,
    this.description,
    this.type,
    this.serial,
  });

  factory Monitor.fromJson(Map<String, dynamic> json) => Monitor(
    id: json["id"],
    manufacturer: json["manufacturer"],
    caption: json["caption"],
    description: json["description"],
    type: json["type"],
    serial: json["serial"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "manufacturer": manufacturer,
    "caption": caption,
    "description": description,
    "type": type,
    "serial": serial,
  };
}

class ProcessorsRel {
  int? id;
  String? manufacturer;
  String? type;
  String? serialnumber;
  String? speed;
  int? cores;
  String? l2CacheSize;
  String? cpuArch;
  int? dataWidth;
  int? currentAddressWidth;
  int? logicalCpus;
  String? voltage;
  String? currentSpeed;
  String? socket;

  ProcessorsRel({
    this.id,
    this.manufacturer,
    this.type,
    this.serialnumber,
    this.speed,
    this.cores,
    this.l2CacheSize,
    this.cpuArch,
    this.dataWidth,
    this.currentAddressWidth,
    this.logicalCpus,
    this.voltage,
    this.currentSpeed,
    this.socket,
  });

  factory ProcessorsRel.fromJson(Map<String, dynamic> json) => ProcessorsRel(
    id: json["id"],
    manufacturer: json["manufacturer"],
    type: json["type"],
    serialnumber: json["serialnumber"],
    speed: json["speed"],
    cores: json["cores"],
    l2CacheSize: json["l2CacheSize"],
    cpuArch: json["cpuArch"],
    dataWidth: json["dataWidth"],
    currentAddressWidth: json["currentAddressWidth"],
    logicalCpus: json["logicalCpus"],
    voltage: json["voltage"],
    currentSpeed: json["currentSpeed"],
    socket: json["socket"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "manufacturer": manufacturer,
    "type": type,
    "serialnumber": serialnumber,
    "speed": speed,
    "cores": cores,
    "l2CacheSize": l2CacheSize,
    "cpuArch": cpuArch,
    "dataWidth": dataWidth,
    "currentAddressWidth": currentAddressWidth,
    "logicalCpus": logicalCpus,
    "voltage": voltage,
    "currentSpeed": currentSpeed,
    "socket": socket,
  };
}

class Storage {
  int? id;
  String? manufacturer;
  String? name;
  String? model;
  String? description;
  String? type;
  int? diskSize;
  String? serialnumber;
  String? firmware;

  Storage({
    this.id,
    this.manufacturer,
    this.name,
    this.model,
    this.description,
    this.type,
    this.diskSize,
    this.serialnumber,
    this.firmware,
  });

  factory Storage.fromJson(Map<String, dynamic> json) => Storage(
    id: json["id"],
    manufacturer: json["manufacturer"],
    name: json["name"],
    model: json["model"],
    description: json["description"],
    type: json["type"],
    diskSize: json["diskSize"],
    serialnumber: json["serialnumber"],
    firmware: json["firmware"],
  );

  Map<String, dynamic> toJson() => {
    "id": id,
    "manufacturer": manufacturer,
    "name": name,
    "model": model,
    "description": description,
    "type": type,
    "diskSize": diskSize,
    "serialnumber": serialnumber,
    "firmware": firmware,
  };
}

class EstadoFisico {
  final String e;
  final String t;
  EstadoFisico({required this.e, required this.t});
}

class EstadoActivo {
  final String codigo;
  final String nombre;
  EstadoActivo({required this.codigo, required this.nombre});
}

class TipoAsignacion {
  final String codigo;
  final String nombre;
  TipoAsignacion({required this.codigo, required this.nombre});
}
