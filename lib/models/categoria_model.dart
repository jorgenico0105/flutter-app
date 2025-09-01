// To parse this JSON data, do
//
//     final Categoria = welcomeFromJson(jsonString);

import 'dart:convert';

List<Categoria> categoriaFromJson(String str) =>
    List<Categoria>.from(json.decode(str).map((x) => Categoria.fromJson(x)));

String categoriaToJson(List<Categoria> data) =>
    json.encode(List<dynamic>.from(data.map((x) => x.toJson())));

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
