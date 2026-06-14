class TagModel {
  String? source_text;
  TagModel({
    this.source_text,
  });

  Map<String, dynamic> toMap() => {
        "source_text": source_text,
      }..removeWhere((key, value) => value == null);

  Map<String, String> toJson() {
    final Map<String, String> data = <String, String>{};
    data["source_text"] = source_text!;
    return data;
  }

  TagModel.fromJson(Map<String, dynamic> json) {
    source_text = json['source_text'];
  }
}
