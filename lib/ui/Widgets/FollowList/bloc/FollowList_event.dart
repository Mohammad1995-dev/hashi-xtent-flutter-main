import 'package:flutter/material.dart';

abstract class FollowListEvent {
  const FollowListEvent();
}

class getFollowList extends FollowListEvent {
  BuildContext context;
  int Page;
  bool isFollowing;
  int userId;
  getFollowList(this.context, this.isFollowing, this.Page, this.userId);
}

class Follow extends FollowListEvent {
  BuildContext context;
  int userId;

  Follow(this.context, this.userId);
}

class UnFollow extends FollowListEvent {
  BuildContext context;
  int userId;

  UnFollow(this.context, this.userId);
}
