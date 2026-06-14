import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class OptionsPublicState {
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;
  OptionsPublicState({
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
  });

  OptionsPublicState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
  }) {
    return OptionsPublicState(
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
    );
  }
}
