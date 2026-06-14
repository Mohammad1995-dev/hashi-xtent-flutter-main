class NewPassBody_model {
  String? hash;
  String? code;
  String? password;
  String? password_confirmation;
  NewPassBody_model({
    this.hash,
    this.code,
    this.password,
    this.password_confirmation,
  });

  Map<String, dynamic> toMap() => {
        "hash": hash,
        "code": code,
        "password": password,
        "password_confirmation": password_confirmation,
      }..removeWhere((key, value) => value == null);

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{};
    data["hash"] = hash!;
    data["code"] = code!;
    data["password"] = password!;
    data["password_confirmation"] = password_confirmation!;
    return data;
  }
}
