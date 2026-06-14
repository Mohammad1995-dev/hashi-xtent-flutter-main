import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';

class MediaModel {
  int? id;
  String? type;
  String? content;
  String? created_at;
  String? created_since;
  String? image;
  String? url;
  // Duration? duration;
  int? views_count;
  int? likes_count;
  int? comments_count;
  bool? liked;
  List<AttachmentResModel>? attachments;
  List<dynamic>? tags;
  List<dynamic>? mentions;
  UserModel? user;
  String? share_url;
  MediaModel({
    this.id,
    this.type,
    this.content,
    this.created_at,
    this.created_since,
    // this.duration,
    this.image,
    this.url,
    this.views_count,
    this.likes_count,
    this.comments_count,
    this.liked,
    this.attachments = const [],
    this.tags,
    this.mentions,
    this.user,
    this.share_url,
  });

  MediaModel.fromJson(Map<String, dynamic> json) {
    id = json["id"];
    type = json["type"];
    content = json["content"];
    url = json["url"];
    image = json["image"];
    created_at = json["created_at"];
    created_since = json["created_since"];
    // if (created_at != null) {
    //   DateTime createAt = DateTime.parse(created_at!);
    //   DateTime now = DateTime.now();
    //   Duration d = now.difference(createAt);
    //   duration = d;
    // } else {
    //   duration = null;
    // }
    views_count = json["views_count"];
    likes_count = json["likes_count"];
    comments_count = json["comments_count"];
    liked = json["liked"];
    attachments = [];
    if(json['attachments']!=null){
      for (var i = 0; i < json['attachments'].length; i++) {
        attachments!.add(AttachmentResModel.fromJson(json['attachments'][i]));
      }
    }
    tags = json["tags"];
    mentions = json["mentions"];
    if(json['attachments']!=null){
      user = UserModel.fromJson(json["user"]);
    }else{
      user = null;
    }

    share_url = json["share_url"];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["type"] = type;
    data["content"] = content;
    data["url"] = url;
    data["image"] = image;
    data["created_at"] = created_at;
    data["created_since"] = created_since;
    // data["duration"] = duration;
    data["views_count"] = views_count;
    data["likes_count"] = likes_count;
    data["comments_count"] = comments_count;
    data["liked"] = liked;
    data["attachments"] = attachments;
    data["tags"] = tags;
    data["mentions"] = mentions;
    if (user != null) data["user"] = user!.toJson();
    data["share_url"] = share_url;
    return data;
  }
}
