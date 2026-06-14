import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class InteractiveListState {
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;

  List<UserModel>? LikesList;
  PaginationModel? LikesPagination;

  InteractiveListState({
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
    this.LikesList = const [],
    this.LikesPagination = null,
  });

  InteractiveListState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
    List<UserModel>? LikesList,
    PaginationModel? LikesPagination,
  }) {
    return InteractiveListState(
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
      LikesList: LikesList ?? this.LikesList,
      LikesPagination: LikesPagination ?? this.LikesPagination,
    );
  }
}
