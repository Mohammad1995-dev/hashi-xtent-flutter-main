import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';

class CityModel {
  int? id;
  int? country_id;
  String? name_ar;
  String? name_en;
  CountryModel? country;
  CityModel({
    this.id,
    this.name_ar,
    this.name_en,
  });

  CityModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    country_id = json['country_id'];
    name_ar = json["name_ar"];
    name_en = json["name_en"];
    if (json["country"] != null)
      country = CountryModel.fromJson(json["country"]);
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["country_id"] = country_id;
    data["name_ar"] = name_ar;
    data["name_en"] = name_en;
    data["country"] = country == null ? null : country!.toJson();
    return data;
  }
}
