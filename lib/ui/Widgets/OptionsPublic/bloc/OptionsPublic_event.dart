import 'package:flutter/material.dart';

abstract class OptionsPublicEvent {
  const OptionsPublicEvent();
}

class Follow extends OptionsPublicEvent {
  BuildContext context;
  int userId;

  Follow(this.context, this.userId);
}

class UnFollow extends OptionsPublicEvent {
  BuildContext context;
  int userId;

  UnFollow(this.context, this.userId);
}
