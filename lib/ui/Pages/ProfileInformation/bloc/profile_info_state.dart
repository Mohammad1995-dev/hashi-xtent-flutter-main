import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class ProfileInfoState {
  CategoryModel? selectedBusiness;
  List<CategoryModel> categories;
  bool loadingCategories;
  StateEnum currentState;
  String errorMessage;
  UserModel? currentUser;
  ErrorsInvalidFieldsModel? InvalidFields;
  ProfileInfoState({
    this.selectedBusiness = null,
    this.categories = const [],
    this.loadingCategories = true,
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
    this.currentUser,
  });

  ProfileInfoState copyWith({
    CategoryModel? selectedBusiness,
    List<CategoryModel>? categories,
    bool? loadingCategories,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
    UserModel? currentUser,
  }) {
    return ProfileInfoState(
      selectedBusiness: selectedBusiness ?? this.selectedBusiness,
      categories: categories ?? this.categories,
      loadingCategories: loadingCategories ?? this.loadingCategories,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
      currentUser: currentUser ?? this.currentUser,
    );
  }
}
