class LinkModel {
  String? type;
  String? link;

  LinkModel({
    this.type,
    this.link,
  });

  LinkModel.fromJson(Map<String, dynamic> json) {
    type = json['type'];
    link = json['link'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["type"] = type!;
    data["link"] = link ?? '';
    return data;
  }
}
