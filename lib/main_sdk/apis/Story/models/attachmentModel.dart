class AttachmentModel {
  String? id;
  String? content_type;
  String? fileExt;
  String? duration;
  String? width;
  String? height;
  AttachmentModel(
      {this.id,
      this.content_type,
      this.fileExt,
      this.duration,
      this.width,
      this.height});

  Map<String, dynamic> toMap() => {
        "id": id,
        "content_type": content_type,
        "fileExt": fileExt,
        "duration": duration,
        "width": width,
        "height": height
      }..removeWhere((key, value) => value == null);

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{};
    data["id"] = id!;
    data["content_type"] = content_type!;
    data["fileExt"] = fileExt!;
    data["duration"] = duration!;
    data["width"] = width!;
    data["height"] = height!;
    return data;
  }
}
