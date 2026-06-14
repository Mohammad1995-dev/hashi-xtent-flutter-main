import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsFieldModel.dart';

class ErrorsInvalidFieldsModel {
  List<ErrorsFieldModel> invalid_fields = [];
  String? code = '';
  String? message = '';
  ErrorsInvalidFieldsModel(
    this.invalid_fields, {
    this.code,
    this.message,
  });

  ErrorsInvalidFieldsModel.fromJson(Map<String, dynamic> json) {
    if (json["invalid_fields"] != null)
      for (var i = 0; i < json["invalid_fields"].length; i++) {
        invalid_fields
            .add(ErrorsFieldModel.fromJson(json["invalid_fields"][i]));
      }
    code = json["code"];
    message = json["message"];
  }
}
