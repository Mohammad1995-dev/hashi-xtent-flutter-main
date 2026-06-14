import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class ForgetPasswordStates {
  double animateHeight;

  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;
  ForgetPasswordStates({
    this.animateHeight = 285,
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
  });
  ForgetPasswordStates copyWith({
    double? animateHeight,
    bool? loading,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
  }) {
    return ForgetPasswordStates(
      animateHeight: animateHeight ?? this.animateHeight,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
    );
  }
}
