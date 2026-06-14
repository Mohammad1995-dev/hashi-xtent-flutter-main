class PaginationModel {
  int? total;
  int? per_page;
  int? current_page;
  int? last_page;
  int? first_page;
  int? next_page;
  int? previous_page;
  PaginationModel({
    this.total,
    this.per_page,
    this.current_page,
    this.last_page,
    this.first_page,
    this.next_page,
    this.previous_page,
  });

  PaginationModel.fromJson(Map<String, dynamic> json) {
    total = json["total"];
    per_page = json["per_page"];
    current_page = json["current_page"];
    last_page = json["last_page"];
    first_page = json["first_page"];
    next_page = json["next_page"];
    previous_page = json["previous_page"];
  }
}
