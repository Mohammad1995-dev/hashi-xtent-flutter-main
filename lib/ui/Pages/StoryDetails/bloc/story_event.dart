import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';

class StoryEvent {}

class getStories extends StoryEvent {
  BuildContext context;
  int index;
  int userId;
  List<UserModel>? users;
  int Page;

  getStories(this.context, this.users, this.userId, this.index, this.Page);
}

class setStoryViewed extends StoryEvent {
  int storyId;
  setStoryViewed(this.storyId);
}

class getStoryViews extends StoryEvent {
  BuildContext context;
  int storyId;
  int Page;

  getStoryViews(this.context, this.storyId, this.Page);
}

class removeStory extends StoryEvent {
  BuildContext context;
  int storyId;
  removeStory(this.context, this.storyId);
}

class Follow extends StoryEvent {
  BuildContext context;
  int userId;

  Follow(this.context, this.userId);
}

class UnFollow extends StoryEvent {
  BuildContext context;
  int userId;

  UnFollow(this.context, this.userId);
}

class EmitList extends StoryEvent {
  int? userId;
  bool? isFollow;
  EmitList(this.userId, this.isFollow);
}

class FollwEvent {}

class FollowE extends FollwEvent {
  BuildContext context;
  int userId;
  FollowE(this.context, this.userId);
}

class UnFollowE extends FollwEvent {
  BuildContext context;
  int userId;

  UnFollowE(this.context, this.userId);
}

class SetFollowing extends FollwEvent {
  BuildContext context;
  bool following;

  SetFollowing(this.context, this.following);
}
