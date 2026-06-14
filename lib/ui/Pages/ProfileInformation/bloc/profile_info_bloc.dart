import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/Category/services/CategoryApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/UserApi.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/MainPage/MainPage.dart';
import 'package:hashi/ui/Pages/ProfileInformation/bloc/profile_info_event.dart';
import 'package:hashi/ui/Pages/ProfileInformation/bloc/profile_info_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class ProfileInfoBloc extends Bloc<ProfileInfoEvent, ProfileInfoState> {
  ProfileInfoBloc() : super(ProfileInfoState()) {
    on<SelectBuisness>(_selectBuisnessEvent);
    on<GetAllBusinessCategory>(_getAllBusinessCategoryEvent);
    on<UpdateProfile>(_updateProfileEvent);
  }

  void _selectBuisnessEvent(
      SelectBuisness event, Emitter<ProfileInfoState> emit) async {
    print("selectedBusiness is ${event.selectedBusiness}");
    emit(state.copyWith(selectedBusiness: event.selectedBusiness));
  }

  void _getAllBusinessCategoryEvent(
      GetAllBusinessCategory event, Emitter<ProfileInfoState> emit) async {
    ResponseState<MessageModel> _response = await CategoryApi().getCategories();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<CategoryModel> Categories = [];
        for (var i = 0; i < _res.data.data['content'].length; i++) {
          Categories.add(CategoryModel.fromJson(_res.data.data['content'][i]));
        }
        currentUser = LocalStorageService().loadUserModel()!;
        emit(state.copyWith(
          categories: Categories,
          loadingCategories: false,
        ));
        if (currentUser.category != null)
          emit(state.copyWith(
              selectedBusiness: Categories.firstWhere(
                  (element) => element.id != currentUser.category!.id)));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  void _updateProfileEvent(
      UpdateProfile event, Emitter<ProfileInfoState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await UserApi().UpdateProfile(event.profileModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        UserModel user = UserModel.fromJson(_res.data.data['user']);

        LocalStorageService().loginType = user.type!.toUpperCase();
        AppLoginType.type = user.type!.toUpperCase().toString();
        LocalStorageService().saveUserModel(user);
        if (_res.data.data["hash"] != null) {
          Navigator.pushNamed(
            event.context,
            Routes.otpVerification,
            arguments: IntArguments(
              OTPType: 4,
              Hash: _res.data.data["hash"],
              email: event.profileModel.email,
            ),
          );
        } else {
          Fluttertoast.showToast(msg: _res.data.title);
        }
        //else Navigator.of(event.context).pop();
        emit(state.copyWith(currentState: StateEnum.start));
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            InvalidFields: invalidFields,
            errorMessage: _res.data.message,
            currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }
}
