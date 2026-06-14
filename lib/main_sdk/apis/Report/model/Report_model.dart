class ReportModel {
  int? id;
  String? title;
  bool? is_other;
  ReportModel({
    this.id,
    this.title,
    this.is_other,
  });

  ReportModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    title = json["title"];
    is_other = json["is_other"];
  }
}
