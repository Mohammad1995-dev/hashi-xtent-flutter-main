import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';

abstract class HomeEvents {
  const HomeEvents();
}

class AtSignListRefresh extends HomeEvents {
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

class Emit extends HomeEvents {
  Emit();
}

class SetNotActivated extends HomeEvents {
  final bool? notActivated;
  SetNotActivated(
    this.notActivated,
  );
}

class SetNewsFeedIsEmpty extends HomeEvents {
  final bool? newsFeedIsEmpty;
  SetNewsFeedIsEmpty(
    this.newsFeedIsEmpty,
  );
}

class SetSomethingWrong extends HomeEvents {
  final bool? somethingWrong;
  SetSomethingWrong(
    this.somethingWrong,
  );
}

class SetAtSignUsersList extends HomeEvents {
  final double? AtSignUsersListHeight;
  final double? AtSignUsersListTopPostion;

  SetAtSignUsersList(
    this.AtSignUsersListHeight,
    this.AtSignUsersListTopPostion,
  );
}

class SetCurrentKey extends HomeEvents {
  final String? currentKey;
  SetCurrentKey(
    this.currentKey,
  );
}

class FillFilteredUsersList extends HomeEvents {
  final List<String>? FilteredUsersList;
  FillFilteredUsersList(
    this.FilteredUsersList,
  );
}

class GetStoriesFeed extends HomeEvents {
  BuildContext context;
  int page;
  GetStoriesFeed(this.context, this.page);
}

class GetReelsFeed extends HomeEvents {
  BuildContext context;
  int page;
  GetReelsFeed(this.context, this.page);
}

class GetSponsoredContent extends HomeEvents {
  BuildContext context;
  int page;
  GetSponsoredContent(this.context, this.page);
}

class GetPostsFeed extends HomeEvents {
  BuildContext context;
  int page;
  GetPostsFeed(this.context, this.page);
}

class likePost extends HomeEvents {
  BuildContext context;
  int PostId;
  likePost(this.context, this.PostId);
}

class unLikePost extends HomeEvents {
  BuildContext context;
  int PostId;
  unLikePost(this.context, this.PostId);
}

class EmitList extends HomeEvents {
  int? userId;
  bool? isFollow;
  EmitList(this.userId, this.isFollow);
}

class removePost extends HomeEvents {
  BuildContext context;
  int PostId;
  removePost(this.context, this.PostId);
}

class UpdatePostEvent extends HomeEvents {
  BuildContext context;
  int PostId;
  String caption;
  List<TagModel> Tags;
  List<MentionModel> Mentions;
  UpdatePostEvent(
      this.context, this.PostId, this.caption, this.Tags, this.Mentions);
}
