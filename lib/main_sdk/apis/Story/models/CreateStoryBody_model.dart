import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachmentModel.dart';

class CreateMediaBodyModel {
  String? type;
  String? content;
  List<AttachmentModel>? attachments;
  List<TagModel>? tags;
  List<MentionModel>? mentions;
  CreateMediaBodyModel({
    this.type,
    this.content,
    this.attachments,
    this.tags,
    this.mentions,
  });

  Map<String, dynamic> toMap() => {
        "type": type,
        "content": content,
        "attachments": attachments,
        "tags": tags,
        "mentions": mentions,
      }..removeWhere((key, value) => value == null);

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["type"] = type.toString();
    data["content"] = content!;
    if (attachments == null) {
      data["attachments"] = null;
    } else {
      List<Map<String, dynamic>> atts = [];
      for (var i = 0; i < attachments!.length; i++) {
        atts.add(attachments![i].toJson());
      }
      data["attachments"] = atts;
    }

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
