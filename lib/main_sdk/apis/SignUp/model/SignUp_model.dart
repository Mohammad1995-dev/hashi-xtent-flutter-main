class SignUpBodyModel {
  String? type;
  String? locale;
  String? name;
  String? email;
  String? password;
  String? password_confirmation;
  String? phone_number;
  int? category_id;
  SignUpBodyModel({
    this.type,
    this.locale,
    this.name,
    this.email,
    this.password,
    this.password_confirmation,
    this.phone_number,
    this.category_id,
  });

  Map<String, dynamic> toMap() => {
        "type": type,
        "locale": locale,
        "name": name,
        "email": email,
        "password": password,
        "password_confirmation": password_confirmation,
        "phone_number": phone_number,
        "category_id": category_id,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["type"] = type!;
    data["locale"] = locale!;
    data["name"] = name!;
    data["email"] = email!;
    data["password"] = password!;
    data["password_confirmation"] = password_confirmation!;
    data["phone_number"] = phone_number;
    data["category_id"] = category_id;
    return data;
  }
}
