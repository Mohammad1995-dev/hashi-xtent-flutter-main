import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';

class UpdatePostBody_model {
  String? id;
  String? content;
  List<TagModel>? tags;
  List<MentionModel>? mentions;
  UpdatePostBody_model({
    this.id,
    this.content,
    this.tags,
    this.mentions,
  });

  Map<String, dynamic> toMap() => {
        "id": id,
        "content": content,
        "tags": tags,
        "mentions": mentions,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id.toString();
    data["content"] = content!;
    if (tags == null) {
      data["tags"] = null;
    } else {
      List<Map<String, dynamic>> tgs = [];
      for (var i = 0; i < tags!.length; i++) {
        tgs.add(tags![i].toJson());
      }
      data["tags"] = tgs;
    }
    if (mentions == null) {
      data["mentions"] = null;
    } else {
      List<Map<String, dynamic>> mns = [];
      for (var i = 0; i < mentions!.length; i++) {
        mns.add(mentions![i].toJson());
      }
      data["mentions"] = mns;
    }
    return data;
  }
}
