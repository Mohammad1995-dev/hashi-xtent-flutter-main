class ContactUsBodyModel {
  String? name;
  String? email;
  String? phone_number;
  String? subject;
  String? message;
  ContactUsBodyModel({
    this.name,
    this.email,
    this.phone_number,
    this.subject,
    this.message,
  });

  Map<String, dynamic> toMap() => {
        "name": name,
        "email": email,
        "phone_number": phone_number,
        "subject": subject,
        "message": message,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["name"] = name!;
    data["email"] = email!;
    data["phone_number"] = phone_number;
    data["subject"] = subject!;
    data["message"] = message!;
    return data;
  }
}
