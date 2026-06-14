class SearchBodyModel {
  String? keyword;
  String? category_id;
  String? country_id;
  String? city_id;
  SearchBodyModel({
    this.keyword,
    this.category_id,
    this.country_id,
    this.city_id,
  });

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["keyword"] = keyword;
    data["category_id"] = category_id;
    data["country_id"] = country_id;
    data["city_id"] = city_id;
    return data;
  }
}
