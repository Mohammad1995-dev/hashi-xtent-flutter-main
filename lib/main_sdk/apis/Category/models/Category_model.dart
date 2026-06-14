class CategoryModel {
  int? id;
  String? title;
  String? sub_title;
  String? published_at;
  String? short_description;
  String? long_description;
  String? image;
  CategoryModel({
    this.id,
    this.title,
    this.sub_title,
    this.published_at,
    this.short_description,
    this.long_description,
    this.image,
  });

  CategoryModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    title = json['title'];
    sub_title = json["sub_title"];
    published_at = json["published_at"];
    short_description = json["short_description"];
    long_description = json["long_description"];
    image = json["image"];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["title"] = title;
    data["sub_title"] = sub_title;
    data["published_at"] = published_at;
    data["short_description"] = short_description;
    data["long_description"] = long_description;
    data["image"] = image;
    return data;
  }
}
