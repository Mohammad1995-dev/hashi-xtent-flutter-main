class UpdatePassBodyModel {
  String? current_password;
  String? new_password;
  String? new_password_confirmation;
  UpdatePassBodyModel({
    this.current_password,
    this.new_password,
    this.new_password_confirmation,
  });

  Map<String, dynamic> toMap() => {
        "current_password": current_password,
        "new_password": new_password,
        "new_password_confirmation": new_password_confirmation,
      }..removeWhere((key, value) => value == null);

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{};
    data["current_password"] = current_password!;
    data["new_password"] = new_password!;
    data["new_password_confirmation"] = new_password_confirmation!;
    return data;
  }
}
