import 'package:flutter/src/widgets/framework.dart';

class NotificationsEvent {}

class getNotifications extends NotificationsEvent {
  BuildContext context;

  getNotifications(this.context);
}
