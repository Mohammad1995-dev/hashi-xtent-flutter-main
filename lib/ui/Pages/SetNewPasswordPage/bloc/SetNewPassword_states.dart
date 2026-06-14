import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SetNewPasswordStates {
  double animateHeight;
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;

  SetNewPasswordStates({
    this.animateHeight = 285,
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
  });
  SetNewPasswordStates copyWith({
    double? animateHeight,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
  }) {
    return SetNewPasswordStates(
      animateHeight: animateHeight ?? this.animateHeight,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
    );
  }
}
