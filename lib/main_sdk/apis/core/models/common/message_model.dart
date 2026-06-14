import 'dart:convert';

class MessageModel {
  bool status;
  String code;
  String title;
  String message;
  dynamic data;
  dynamic errors;

  MessageModel({
    this.status = false,
    this.code = '',
    this.title = 'Unknown Error',
    this.message = 'Unknown Error',
    this.data,
    this.errors,
  });

  factory MessageModel.fromJson(Map<String, dynamic> json) =>
      MessageModel.fromMap(json);

  String toJson() => json.encode(toMap());

  // factory MessageModel.EmptyMessageSuccess() => MessageModel(isSuccess: true);

  factory MessageModel.fromMap(Map<String, dynamic> json) => MessageModel(
        status: json['status'] ?? false,
        code: json['code'] ?? '',
        title: json['title'] ?? 'Unknown Error',
        message: json['message'] ?? 'Unknown Error',
        data: json['data'] ?? '',
        errors: json['errors'] ?? '',
      );

  Map<String, dynamic> toMap() => {
        'title': title,
        'message': message,
        'code': code,
        'status': status,
        'data': data,
        'errors': errors,
      };
}
