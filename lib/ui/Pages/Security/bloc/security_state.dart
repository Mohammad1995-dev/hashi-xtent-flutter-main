import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SecurityState {
  StateEnum currentState;
  ErrorsInvalidFieldsModel? InvalidFields;
  String errorMessage;

  SecurityState({
    this.currentState = StateEnum.start,
    this.InvalidFields,
    this.errorMessage = "",
  });

  SecurityState copyWith({
    StateEnum? currentState,
    ErrorsInvalidFieldsModel? InvalidFields,
    String? errorMessage,
  }) {
    return SecurityState(
      currentState: currentState ?? this.currentState,
      InvalidFields: InvalidFields ?? this.InvalidFields,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
