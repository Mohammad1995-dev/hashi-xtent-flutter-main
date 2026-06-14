class FeatureModel {
  int? id;
  String? tag;
  List<dynamic>? arr;
  FeatureModel({
    this.id,
    this.tag,
    this.arr,
  });

  FeatureModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    tag = json["tag"];
    arr = json["arr"]['content'];
  }
}
