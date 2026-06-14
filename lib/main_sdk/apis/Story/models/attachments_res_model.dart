class AttachmentResModel {
  String? asset;
  String? type;
  String? preview;
  String? poster;
  Duration? duration;
  double? height;
  double? width;
  AttachmentResModel(
      {this.asset,
      this.type,
      this.duration,
      this.preview,
      this.poster,
      this.height,
      this.width});

  AttachmentResModel.fromJson(Map<String, dynamic> json) {
    asset = json["asset"];
    type = json["type"];
    preview = json["preview"];
    poster = json["poster"];
    width = json["width"] == 0 ? 300 : json["width"].toDouble();
    height = json["height"] == 0 ? 300 : json["height"].toDouble();
    duration = new Duration(seconds: json["duration"] ?? 5);
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["asset"] = asset;
    data["type"] = type;
    data["preview"] = preview;
    data["poster"] = poster;
    data["width"] = width;
    data["height"] = height;
    return data;
  }
}
