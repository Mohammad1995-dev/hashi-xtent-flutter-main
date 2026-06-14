import 'package:flutter/material.dart';

abstract class LocalEvent {
  const LocalEvent();
}

class ChangeLocalEvent extends LocalEvent {
  final String languageCode;
  BuildContext context;
  ChangeLocalEvent(this.languageCode, this.context);
}
