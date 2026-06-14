class BankModel {
  int? id;
  int? ordering;
  String? image;
  String? name;
  String? account_number;
  String? account_holder_name;
  String? other_info;
  String? iban;
  String? swift;

  BankModel({
    this.id,
    this.ordering,
    this.image,
    this.name,
    this.account_number,
    this.account_holder_name,
    this.other_info,
    this.iban,
    this.swift,
  });

  BankModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    ordering = json['ordering'];
    image = json['image'];
    name = json['name'];
    account_number = json['account_number'];
    account_holder_name = json['account_holder_name'];
    other_info = json['other_info'];
    iban = json['iban'];
    swift = json['swift'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["ordering"] = ordering;
    data["image"] = image;
    data["name"] = name;
    data["account_number"] = account_number;
    data["account_holder_name"] = account_holder_name;
    data["other_info"] = other_info;
    data["iban"] = iban;
    data["swift"] = swift;
    return data;
  }
}
