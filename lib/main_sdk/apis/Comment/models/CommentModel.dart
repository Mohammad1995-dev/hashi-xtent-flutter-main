import 'package:hashi/main_sdk/apis/user/model/user_model.dart';

class CommentModel {
  int? id;
  String? comment;
  String? created_at;
  Duration? duration;
  int? likes_count;
  bool? liked;
  UserModel? user;
  CommentModel({
    this.id,
    this.comment,
    this.created_at,
    this.duration,
    this.likes_count,
    this.liked,
    this.user,
  });

  CommentModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    comment = json["comment"];
    created_at = json["created_at"];
    if (created_at != null) {
      DateTime createAt = DateTime.parse(created_at!);
      DateTime now = DateTime.now();
      Duration d = now.difference(createAt);
      duration = d;
    } else {
      duration = null;
    }
    likes_count = json["likes_count"];
    liked = json["liked"];
    user = UserModel.fromJson(json["user"]);
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["comment"] = comment;
    data["created_at"] = created_at;
    data["duration"] = duration;
    data["likes_count"] = likes_count;
    data["liked"] = liked;
    if (user != null) data["user"] = user!.toJson();
    return data;
  }
}
