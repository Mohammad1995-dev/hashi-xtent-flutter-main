import 'package:flutter/material.dart';

abstract class InteractiveListEvent {
  const InteractiveListEvent();
}

class getInteractiveList extends InteractiveListEvent {
  BuildContext context;
  int ContentId;
  int Page;
  String mediaType;
  bool isView;
  getInteractiveList(
      this.context, this.ContentId, this.mediaType, this.isView, this.Page);
}

class Follow extends InteractiveListEvent {
  BuildContext context;
  int userId;

  Follow(this.context, this.userId);
}

class UnFollow extends InteractiveListEvent {
  BuildContext context;
  int userId;

  UnFollow(this.context, this.userId);
}
