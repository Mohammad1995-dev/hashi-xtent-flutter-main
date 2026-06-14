class ErrorsFieldModel {
  String? field;
  String? message;
  ErrorsFieldModel({
    this.field,
    this.message,
  });

  ErrorsFieldModel.fromJson(Map<String, dynamic> json) {
    field = json["field"];
    message = json["message"];
  }
}
