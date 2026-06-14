import 'package:flutter/src/widgets/framework.dart';
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:image_picker/image_picker.dart';

class AddPostEvent {}

class AddPostE extends AddPostEvent {
  BuildContext context;
  List<XFile>? pickedFiles;
  String caption;
  String mediaType;
  List<TagModel> Tags;
  List<MentionModel> Mentions;
  AddPostE(this.context, this.pickedFiles, this.caption, this.mediaType,
      this.Tags, this.Mentions);
}

class GetMentionsList extends AddPostEvent {
  BuildContext context;
  int page;
  String search;
  GetMentionsList(this.context, this.page, this.search);
}

class LoadUserData extends AddPostEvent {
  BuildContext context;
  int userId;
  LoadUserData(this.context, this.userId);
}

class Emit1 extends AddPostEvent {}
/*
class UpdatePostEvent extends AddPostEvent {
  BuildContext context;
  int PostId;
  String caption;
  List<TagModel> Tags;
  UpdatePostEvent(this.context, this.PostId, this.caption, this.Tags);
}
*/