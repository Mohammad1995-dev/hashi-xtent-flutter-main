import 'package:flutter/src/widgets/framework.dart';
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:image_picker/image_picker.dart';

class CreateStoryEvent {}

class CreateStoryE extends CreateStoryEvent {
  BuildContext context;
  XFile pickedFile;
  String caption;
  List<TagModel> Tags;
  List<MentionModel> Mentions;
  String mediaType;
  Duration? duration;
  CreateStoryE(this.context, this.pickedFile, this.caption, this.Tags,
      this.Mentions, this.mediaType, this.duration);
}

class CreateReelE extends CreateStoryEvent {
  BuildContext context;
  XFile pickedFile;
  String caption;
  List<TagModel> Tags;
  List<MentionModel> Mentions;
  String mediaType;
  Duration? duration;
  CreateReelE(this.context, this.pickedFile, this.caption, this.Tags,
      this.Mentions, this.mediaType, this.duration);
}
