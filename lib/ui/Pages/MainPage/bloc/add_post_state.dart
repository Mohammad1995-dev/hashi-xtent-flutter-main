import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class AddPostState {
  StateEnum currentState;
  StateEnum UserState;
  UserModel? user;
  String errorMessage;
  //List<Map<String, dynamic>>? imageList = [];
  bool mentionsListLoading;
  List<UserModel> mentionsList;
  PaginationModel? mentionsListPagination;
  //TextEditingController? PostContentControllers = new TextEditingController(text: "sss");
  AddPostState({
    this.currentState = StateEnum.start,
    this.UserState = StateEnum.loading,
    this.user = null,
    this.errorMessage = '',
    this.mentionsListLoading = false,
    this.mentionsList = const [],
    this.mentionsListPagination,
  });

  AddPostState copyWith(
      {StateEnum? currentState,
      StateEnum? UserState,
      String? errorMessage,
      bool? mentionsListLoading,
      List<UserModel>? mentionsList,
      PaginationModel? mentionsListPagination,
      UserModel? user}) {
    return AddPostState(
        currentState: currentState ?? this.currentState,
        errorMessage: errorMessage ?? this.errorMessage,
        mentionsListLoading: mentionsListLoading ?? this.mentionsListLoading,
        mentionsList: mentionsList ?? this.mentionsList,
        mentionsListPagination:
            mentionsListPagination ?? this.mentionsListPagination,
        UserState: UserState ?? this.UserState,
        user: user ?? this.user);
  }
}
