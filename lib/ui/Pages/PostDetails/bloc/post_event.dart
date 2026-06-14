import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';

class PostEvent {}

class getPosts extends PostEvent {
  BuildContext context;
  int userId;
  int Page;
  getPosts(this.context, this.userId, this.Page);
}

class getPostDetails extends PostEvent {
  BuildContext context;
  int postId;

  getPostDetails(this.context, this.postId);
}

class setPostViewed extends PostEvent {
  int postId;
  setPostViewed(this.postId);
}

class getPostViews extends PostEvent {
  BuildContext context;
  int postId;
  int Page;

  getPostViews(this.context, this.postId, this.Page);
}

class removePost extends PostEvent {
  BuildContext context;
  int postId;
  removePost(this.context, this.postId);
}

class getPostLikes extends PostEvent {
  BuildContext context;
  int postId;
  int Page;

  getPostLikes(this.context, this.postId, this.Page);
}

class likePost extends PostEvent {
  BuildContext context;
  int postId;
  likePost(this.context, this.postId);
}

class unlikePost extends PostEvent {
  BuildContext context;
  int postId;
  unlikePost(this.context, this.postId);
}

class UpdatePostEvent extends PostEvent {
  BuildContext context;
  int PostId;
  String caption;
  List<TagModel> Tags;
  UpdatePostEvent(this.context, this.PostId, this.caption, this.Tags);
}

class getPostComments extends PostEvent {
  BuildContext context;
  int postId;
  int Page;

  getPostComments(this.context, this.postId, this.Page);
}

class createComment extends PostEvent {
  BuildContext context;
  int postId;
  String comment;
  createComment(this.context, this.postId, this.comment);
}

class updateComment extends PostEvent {
  BuildContext context;
  int commentId;
  String comment;
  updateComment(this.context, this.commentId, this.comment);
}

class likeComment extends PostEvent {
  BuildContext context;
  int commentId;
  likeComment(this.context, this.commentId);
}

class unlikeComment extends PostEvent {
  BuildContext context;
  int commentId;
  unlikeComment(this.context, this.commentId);
}

class removeComment extends PostEvent {
  BuildContext context;
  int commentId;
  removeComment(this.context, this.commentId);
}

class SetAtSignUsersList extends PostEvent {
  final double? AtSignUsersListHeight;
  final double? AtSignUsersListTopPostion;

  SetAtSignUsersList(
    this.AtSignUsersListHeight,
    this.AtSignUsersListTopPostion,
  );
}

class SetCurrentKey extends PostEvent {
  final String? currentKey;
  SetCurrentKey(
    this.currentKey,
  );
}

class FillFilteredUsersList extends PostEvent {
  final List<String>? FilteredUsersList;
  FillFilteredUsersList(
    this.FilteredUsersList,
  );
}

class Emit extends PostEvent {
  Emit();
}

class AtSignListRefresh extends PostEvent {
  final double? AtSignUsersListHeight;
  final double? AtSignUsersListTopPostion;
  final List<String>? FilteredUsersList;
  final String? currentKey;
  AtSignListRefresh(
    this.AtSignUsersListHeight,
    this.AtSignUsersListTopPostion,
    this.FilteredUsersList,
    this.currentKey,
  );
}
