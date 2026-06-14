class PeriodModel {
  String? day;
  String? open;
  String? close;

  PeriodModel({
    this.day,
    this.open,
    this.close,
  });

  PeriodModel.fromJson(Map<String, dynamic> json) {
    day = json['day'];
    open = json['open'];
    close = json['close'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["day"] = day!;
    data["open"] = open ?? '';
    data["close"] = close ?? '';
    return data;
  }
}
