import 'package:hashi/main_sdk/apis/Story/models/attachmentModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class CreateStoryState {
  StateEnum currentState;

  String errorMessage;
  AttachmentModel? attachment;
  CreateStoryState({
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.attachment,
  });

  CreateStoryState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    AttachmentModel? attachment,
  }) {
    return CreateStoryState(
      currentState: currentState ?? this.currentState,
      attachment: attachment ?? this.attachment,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
