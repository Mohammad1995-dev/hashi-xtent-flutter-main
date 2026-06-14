import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SettingState {
  StateEnum currentState;
  ErrorsInvalidFieldsModel? InvalidFields;
  String errorMessage;
  StateEnum detailsState;

  SettingState({
    this.currentState = StateEnum.start,
    this.InvalidFields,
    this.errorMessage = "",
    this.detailsState = StateEnum.start,
  });

  SettingState copyWith({
    StateEnum? currentState,
    ErrorsInvalidFieldsModel? InvalidFields,
    String? errorMessage,
    StateEnum? detailsState,
  }) {
    return SettingState(
      currentState: currentState ?? this.currentState,
      InvalidFields: InvalidFields ?? this.InvalidFields,
      errorMessage: errorMessage ?? this.errorMessage,
      detailsState: detailsState ?? this.detailsState,
    );
  }
}
