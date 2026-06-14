class MentionModel {
  String? id;
  String? source_text;
  MentionModel({
    this.id,
    this.source_text,
  });

  Map<String, dynamic> toMap() => {
        "id": id,
        "source_text": source_text,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, String>{};
    data["id"] = id!;
    data["source_text"] = source_text!;
    return data;
  }

  MentionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    source_text = json['source_text'];
  }
}
