class PaymentBodyModel {
  String? method;
  int? package_id;
  int? bank_id;
  PaymentBodyModel({
    this.method,
    this.package_id,
    this.bank_id,
  });

  PaymentBodyModel.fromJson(Map<String, dynamic> json) {
    method = json['method'];
    package_id = json['package_id'];
    bank_id = json['bank_id'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["method"] = method;
    data["package_id"] = package_id;
    data["bank_id"] = bank_id;
    return data;
  }
}
