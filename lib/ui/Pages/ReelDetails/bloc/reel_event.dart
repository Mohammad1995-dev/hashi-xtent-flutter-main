import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';

class ReelEvent {}

class getReelsByUser extends ReelEvent {
  BuildContext context;
  int userId;
  int Page;

  getReelsByUser(this.context, this.userId, this.Page);
}

class getReels extends ReelEvent {
  BuildContext context;
  int Page;
  bool myProfile;
  List<MediaModel>? Reels;
  getReels(this.context, this.Page, this.Reels,this.myProfile);
}

class setReelViewed extends ReelEvent {
  int ReelId;
  setReelViewed(this.ReelId);
}

class getReelViews extends ReelEvent {
  BuildContext context;
  int ReelId;
  int Page;

  getReelViews(this.context, this.ReelId, this.Page);
}

class removeReel extends ReelEvent {
  BuildContext context;
  int ReelId;
  removeReel(this.context, this.ReelId);
}

class getReelLikes extends ReelEvent {
  BuildContext context;
  int ReelId;
  int Page;

  getReelLikes(this.context, this.ReelId, this.Page);
}

class likeReel extends ReelEvent {
  BuildContext context;
  int ReelId;
  likeReel(this.context, this.ReelId);
}

class unlikeReel extends ReelEvent {
  BuildContext context;
  int ReelId;
  unlikeReel(this.context, this.ReelId);
}

class UpdateReelEvent extends ReelEvent {
  BuildContext context;
  int ReelId;
  String caption;
  List<TagModel> Tags;

  List<MentionModel> Mentions;
  UpdateReelEvent(
      this.context, this.ReelId, this.caption, this.Tags, this.Mentions);
}

class getReelComments extends ReelEvent {
  BuildContext context;
  int ReelId;
  int Page;

  getReelComments(this.context, this.ReelId, this.Page);
}

class createComment extends ReelEvent {
  BuildContext context;
  int ReelId;
  String comment;
  createComment(this.context, this.ReelId, this.comment);
}

class updateComment extends ReelEvent {
  BuildContext context;
  int commentId;
  String comment;
  updateComment(this.context, this.commentId, this.comment);
}

class likeComment extends ReelEvent {
  BuildContext context;
  int commentId;
  likeComment(this.context, this.commentId);
}

class unlikeComment extends ReelEvent {
  BuildContext context;
  int commentId;
  unlikeComment(this.context, this.commentId);
}

class removeComment extends ReelEvent {
  BuildContext context;
  int commentId;
  int ReelId;
  removeComment(this.context, this.commentId, this.ReelId);
}

class Follow extends ReelEvent {
  BuildContext context;
  int userId;

  Follow(this.context, this.userId);
}

class UnFollow extends ReelEvent {
  BuildContext context;
  int userId;

  UnFollow(this.context, this.userId);
}

class EmitList extends ReelEvent {
  int? userId;
  bool? isFollow;
  EmitList(this.userId, this.isFollow);
}
