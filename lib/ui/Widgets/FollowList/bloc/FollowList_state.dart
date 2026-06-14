import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class FollowListState {
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;

  List<UserModel>? FollowList;
  PaginationModel? FollowPagination;

  FollowListState({
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
    this.FollowList = const [],
    this.FollowPagination = null,
  });

  FollowListState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
    List<UserModel>? FollowList,
    PaginationModel? FollowPagination,
  }) {
    return FollowListState(
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
      FollowList: FollowList ?? this.FollowList,
      FollowPagination: FollowPagination ?? this.FollowPagination,
    );
  }
}
