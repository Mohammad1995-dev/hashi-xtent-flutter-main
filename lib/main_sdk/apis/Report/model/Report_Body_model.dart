class ReportBodyModel {
  String? content_id;
  String? complaint_id;
  String? note;
  ReportBodyModel({
    this.content_id,
    this.complaint_id,
    this.note,
  });

  Map<String, dynamic> toMap() => {
        "content_id": content_id,
        "complaint_id": complaint_id,
        "note": note,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["content_id"] = content_id;
    data["complaint_id"] = complaint_id;
    data["note"] = note;

    return data;
  }
}
