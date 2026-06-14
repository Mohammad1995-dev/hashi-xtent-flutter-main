import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/Social.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Notification/DeviceTypes.dart';
import 'package:hashi/main_sdk/apis/Notification/services/NotificationApis.dart';
import 'package:hashi/main_sdk/apis/SignIn/services/SignInApis.dart';
import 'package:hashi/main_sdk/apis/Social/models/SocialBody_model.dart';
import 'package:hashi/main_sdk/apis/Social/services/SocialApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_events.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class SignInBlocs extends Bloc<SignInEvents, SignInStates> {
  SignInBlocs() : super(SignInStates()) {
    on<Animate1>(_animatEvent);
    on<SignInEvent>(_signInEvent);
    on<signInWithFacebook>(_signInWithFacebook);
    on<signInWithGmail>(_signInWithGmail);
  }
  void _animatEvent(Animate1 event, Emitter<SignInStates> emit) async {
    await Future.delayed(
      const Duration(milliseconds: 50),
      () {
        print("animateHeight is ${event.animateHeight}");
        emit(state.copyWith(animateHeight: event.animateHeight));
      },
    );
  }

  void _signInEvent(SignInEvent event, Emitter<SignInStates> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await SignInApi().SignIn(event.email.trim(), event.password);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        if (await saveData(_res))
          Navigator.pushNamed(event.context, Routes.mainPage);
        else {
          UserModel user = UserModel.fromJson(_res.data.data['user']);
          if (user.type == UserType.personal) {
            Navigator.pushNamed(event.context, Routes.signUpPersonalExtra);
          } else {
            Navigator.pushNamed(event.context, Routes.signUpBuisnessExtra);
          }
        }
        emit(state.copyWith(currentState: StateEnum.start));
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            InvalidFields: invalidFields,
            errorMessage: _res.data.message,
            currentState: StateEnum.start));
        if (_res.data.code == '423') {
          Fluttertoast.showToast(
              msg: getLang(event.context, LangKey.EmailOrPasswordIsInCorrect));
        } else {
          Fluttertoast.showToast(msg: _res.data.message);
        }
        emit(state.copyWith(currentState: StateEnum.start));
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  FutureOr<void> _signInWithFacebook(
      signInWithFacebook event, Emitter<SignInStates> emit) async {
    UserCredential? user = await Social.signInWithFacebook();
    if (user == null) {
      return;
    }
    print(user);
    emit(state.copyWith(loading: true));
    SocialBodyModel bodyModel = SocialBodyModel(
        driver: 'facebook',
        email: user.user!.email,
        locale: LocalStorageService().language ?? 'en',
        token: user.credential!.accessToken,
        type: 'PERSONAL');

    ResponseState<MessageModel> _response =
        await SocialApi().SocialRequest(bodyModel);

    emit(state.copyWith(loading: false));

    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        if (await saveData(_res))
          Navigator.pushNamed(event.context, Routes.mainPage);
        else
          Navigator.pushNamed(event.context, Routes.signUpPersonalExtra);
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
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  FutureOr<void> _signInWithGmail(
      signInWithGmail event, Emitter<SignInStates> emit) async {
    UserCredential? user = await Social.signInWithGoogle();
    if (user == null) {
      return;
    }
    emit(state.copyWith(loading: true));

    SocialBodyModel bodyModel = SocialBodyModel(
        driver: 'google',
        email: user.user!.email,
        locale: LocalStorageService().language ?? 'en',
        token: user.credential!.accessToken,
        type: 'PERSONAL');

    ResponseState<MessageModel> _response =
        await SocialApi().SocialRequest(bodyModel);

    emit(state.copyWith(loading: false));

    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        if (await saveData(_res))
          Navigator.pushNamed(event.context, Routes.mainPage);
        else
          Navigator.pushNamed(event.context, Routes.signUpPersonalExtra);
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
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  Future<bool> saveData(SuccessState<MessageModel> _res) async {
    UserModel user = UserModel.fromJson(_res.data.data['user']);
    LocalStorageService().loginType = user.type!.toUpperCase();
    LocalStorageService().saveUserModel(user);
    LocalStorageService().token = "Bearer " + _res.data.data['token'];
    AppLoginType.type = user.type!.toUpperCase().toString();
    if (LocalStorageService().FCMtoken != null) {
      ResponseState<MessageModel> _res = await NotificationApi().SaveToken(
          fcmToken: LocalStorageService().FCMtoken!,
          deviceType: DeviceTypes.android);
      if (_res is SuccessState) {}
    }
    if (user.country == null ||
        user.city == null ||
        user.address == null ||
        user.address == "") {
      return false;
    }
    return true;
  }
}
