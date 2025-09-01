import 'dart:convert';

ApiResponse apiResponseFromJson(String str) =>
    ApiResponse.fromJson(json.decode(str));

String apiResponseToJson(ApiResponse data) => json.encode(data.toJson());

class ApiResponse {
  ApiResponse({
    this.status = true,
    this.statusCode = 200,
    this.data,
    this.message = '',
  });

  bool status;
  int statusCode;
  dynamic data;
  String message;

  factory ApiResponse.fromJson(Map<String, dynamic> json) => ApiResponse(
    status: json["status"],
    statusCode: json["statusCode"],
    data: json["data"],
    message: json["message"],
  );

  Map<String, dynamic> toJson() => {
    "status": status,
    "statusCode": statusCode,
    "data": data,
    "message": message,
  };
}

class ResponseServicesModel {
  ResponseServicesModel({required this.success, this.message = '', this.data});

  final bool success;
  final String message;
  final dynamic data;

  factory ResponseServicesModel.fromJson(Map<String, dynamic> json) =>
      ResponseServicesModel(
        success: json["success"],
        message: json["message"],
        data: json["data"],
      );

  Map<String, dynamic> toJson() => {
    "success": success,
    "message": message,
    "data": data,
  };
}
