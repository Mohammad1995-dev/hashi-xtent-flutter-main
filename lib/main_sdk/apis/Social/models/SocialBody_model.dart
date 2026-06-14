class SocialBodyModel {
  String? type;
  String? locale;
  String? email;
  String? token;
  String? driver;
  SocialBodyModel({
    this.type,
    this.locale,
    this.email,
    this.token,
    this.driver,
  });

  Map<String, dynamic> toMap() => {
        "type": type,
        "locale": locale,
        "email": email,
        "token": token,
        "driver": driver,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["type"] = type!;
    data["locale"] = locale!;
    data["email"] = email!;
    data["token"] = token!;
    data["driver"] = driver!;
    return data;
  }
}
