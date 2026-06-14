class CountryModel {
  int? id;
  String? name_ar;
  String? name_en;
  CountryModel({
    this.id,
    this.name_ar,
    this.name_en,
  });

  CountryModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    name_ar = json["name_ar"];
    name_en = json["name_en"];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["name_ar"] = name_ar;
    data["name_en"] = name_en;
    return data;
  }
}
