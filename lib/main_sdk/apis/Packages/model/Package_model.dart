class PackageModel {
  int? id;
  int? period;
  int? price;
  String? title;
  List<dynamic>? arr;

  PackageModel({
    this.id,
    this.period,
    this.price,
    this.title,
    this.arr,
  });

  PackageModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    period = json["period"];
    price = json["price"];
    title = json["title"];
    arr = json["arr"]['content'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["period"] = period;
    data["price"] = price;
    data["title"] = title;
    data["arr"]["content"] = arr;
    return data;
  }
}
