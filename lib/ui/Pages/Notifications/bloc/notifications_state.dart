import 'package:hashi/main_sdk/apis/Notification/model/notification_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class NotificationsState {
  StateEnum currentState;

  String errorMessage;
  List<NotificationModel> notifications;
  NotificationsState({
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.notifications = const [],
  });

  NotificationsState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    List<NotificationModel>? notifications,
  }) {
    return NotificationsState(
      currentState: currentState ?? this.currentState,
      notifications: notifications ?? this.notifications,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
