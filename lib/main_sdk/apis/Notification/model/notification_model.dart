class NotificationModel {
  String? id;
  String? title;
  String? body;
  String? icon;
  String? created_at;
  Duration? duration;
  String? type;
  String? data_type;
  String? FROM_USER_ID;
  String? FROM_USER_NAME;
  NotificationModel(
      {this.id,
      this.title,
      this.body,
      this.icon,
      this.created_at,
      this.duration,
      this.type,
      this.data_type,
      this.FROM_USER_ID,
      this.FROM_USER_NAME});

  NotificationModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    body = json['body'];
    icon = json['icon'];
    created_at = json['created_at'];
    if (created_at != null) {
      DateTime createAt = DateTime.parse(created_at!);
      DateTime now = DateTime.now();
      Duration d = now.difference(createAt);
      duration = d;
    } else {
      duration = null;
    }
    type = json['type'];
    data_type = json['data_type'];
    FROM_USER_ID = json.containsKey('FROM_USER_ID') ? json['FROM_USER_ID'] : '';
    FROM_USER_NAME =
        json.containsKey('FROM_USER_NAME') ? json['FROM_USER_NAME'] : '';
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["title"] = title;
    data["body"] = body;
    data["icon"] = icon;
    data["created_at"] = created_at;
    data["duration"] = duration;
    data["type"] = type;
    data["data_type"] = data_type;
    return data;
  }
}
