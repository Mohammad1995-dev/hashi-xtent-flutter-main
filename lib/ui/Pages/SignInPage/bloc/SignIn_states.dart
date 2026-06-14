import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SignInStates {
  double animateHeight;
  bool loading;

  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;
  SignInStates({
    this.animateHeight = 213,
    this.loading = false,
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
  });

  SignInStates copyWith({
    double? animateHeight,
    bool? loading,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
  }) {
    return SignInStates(
      animateHeight: animateHeight ?? this.animateHeight,
      loading: loading ?? this.loading,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
    );
  }
}
