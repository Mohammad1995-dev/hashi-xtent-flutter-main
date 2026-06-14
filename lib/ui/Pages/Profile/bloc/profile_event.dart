import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';

class ProfileEvent {}

class getPosts extends ProfileEvent {
  BuildContext context;
  int userId;
  int currentUserId;
  int Page;

  getPosts(this.context, this.userId, this.currentUserId, this.Page);
}

class getGallery extends ProfileEvent {
  BuildContext context;
  int userId;
  int Page;

  getGallery(this.context, this.userId, this.Page);
}

class setPostViewed extends ProfileEvent {
  int PostId;
  setPostViewed(this.PostId);
}

class getPostLikes extends ProfileEvent {
  BuildContext context;
  int PostId;
  int Page;

  getPostLikes(this.context, this.PostId, this.Page);
}

class removePost extends ProfileEvent {
  BuildContext context;
  int PostId;
  removePost(this.context, this.PostId);
}

class UpdatePostEvent extends ProfileEvent {
  BuildContext context;
  int PostId;
  String caption;
  List<TagModel> Tags;
  UpdatePostEvent(this.context, this.PostId, this.caption, this.Tags);
}

class likePost extends ProfileEvent {
  BuildContext context;
  int PostId;
  likePost(this.context, this.PostId);
}

class pinnPost extends ProfileEvent {
  BuildContext context;
  int PostId;
  bool pinn;
  pinnPost(this.context, this.PostId, this.pinn);
}

class unLikePost extends ProfileEvent {
  BuildContext context;
  int PostId;
  unLikePost(this.context, this.PostId);
}

class SetAtSignUsersList extends ProfileEvent {
  final double? AtSignUsersListHeight;
  final double? AtSignUsersListTopPostion;

  SetAtSignUsersList(
    this.AtSignUsersListHeight,
    this.AtSignUsersListTopPostion,
  );
}

class SetCurrentKey extends ProfileEvent {
  final String? currentKey;
  SetCurrentKey(
    this.currentKey,
  );
}

class FillFilteredUsersList extends ProfileEvent {
  final List<String>? FilteredUsersList;
  FillFilteredUsersList(
    this.FilteredUsersList,
  );
}

class Emit extends ProfileEvent {
  Emit();
}

class AtSignListRefresh extends ProfileEvent {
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

class getReelsByUser extends ProfileEvent {
  BuildContext context;
  int userId;
  int Page;

  getReelsByUser(this.context, this.userId, this.Page);
}

class Follow extends ProfileEvent {
  BuildContext context;
  int userId;
  int currentUserId;
  Follow(this.context, this.userId, this.currentUserId);
}

class UnFollow extends ProfileEvent {
  BuildContext context;
  int userId;
  int currentUserId;
  UnFollow(this.context, this.userId, this.currentUserId);
}

class LoadUserData extends ProfileEvent {
  BuildContext context;
  int userId;
  int currentUserId;
  LoadUserData(this.context, this.userId, this.currentUserId);
}

class RefreshLoadUserData extends ProfileEvent {
  BuildContext context;
  int userId;
  int currentUserId;
  RefreshLoadUserData(this.context, this.userId, this.currentUserId);
}

class EmitList extends ProfileEvent {
  int? userId;
  bool? isFollow;
  int currentUserId;
  EmitList(this.userId, this.isFollow, this.currentUserId);
}
