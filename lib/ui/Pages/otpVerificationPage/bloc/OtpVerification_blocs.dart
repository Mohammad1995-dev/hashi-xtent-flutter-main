import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Notification/DeviceTypes.dart';
import 'package:hashi/main_sdk/apis/Notification/services/NotificationApis.dart';
import 'package:hashi/main_sdk/apis/ResetPassword/services/ResetPasswordApis.dart';
import 'package:hashi/main_sdk/apis/SignUp/services/SignUpApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/service/UserApi.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/otpVerificationPage/bloc/OtpVerification_events.dart';
import 'package:hashi/ui/Pages/otpVerificationPage/bloc/OtpVerification_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class OtpVerificationBlocs
    extends Bloc<OtpVerificationEvents, OtpVerificationStates> {
  OtpVerificationBlocs(double i)
      : super(OtpVerificationStates(animateHeight: i)) {
    on<Animate>(_animatEvent);
    on<SignUpConfirm>(_signUpConfirmEvent);
  }

  void _animatEvent(Animate event, Emitter<OtpVerificationStates> emit) async {
    await Future.delayed(
      const Duration(milliseconds: 40),
      () {
        print("animateHeight is ${event.animateHeight}");
        emit(state.copyWith(
          animateHeight: event.animateHeight,
        ));
      },
    );
  }

  void _signUpConfirmEvent(
      SignUpConfirm event, Emitter<OtpVerificationStates> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response = event.OTPType == 3
        ? await ResetPasswordApi().ResetPasswordValidate(event.Code, event.hash)
        : event.OTPType == 4
            ? await UserApi().ChangeEmailConfirm(event.hash, event.Code)
            : await SignUpApi().SignUpConfirm(event.hash, event.Code);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        if (event.OTPType == 1) {
          String token = _res.data.data["token"];
          LocalStorageService().token = "Bearer " + token;

          if (LocalStorageService().FCMtoken != null) {
            ResponseState<MessageModel> _res = await NotificationApi()
                .SaveToken(
                    fcmToken: LocalStorageService().FCMtoken!,
                    deviceType: DeviceTypes.android);
            if (_res is SuccessState) {}
            Navigator.pushNamed(event.context, Routes.signUpBuisnessExtra);
          }
        }
        if (event.OTPType == 2) {
          String token = _res.data.data["token"];
          LocalStorageService().token = "Bearer " + token;

          if (LocalStorageService().FCMtoken != null) {
            ResponseState<MessageModel> _res = await NotificationApi()
                .SaveToken(
                    fcmToken: LocalStorageService().FCMtoken!,
                    deviceType: DeviceTypes.android);
            if (_res is SuccessState) {}
            Navigator.pushNamed(event.context, Routes.signUpPersonalExtra);
          }
        }
        if (event.OTPType == 3)
          Navigator.pushNamed(event.context, Routes.setNewPassword,
              arguments:
                  SetNewPasswordArguments(Hash: event.hash, code: event.Code));
        if (event.OTPType == 4) Navigator.of(event.context).pop();
        emit(state.copyWith(currentState: StateEnum.start));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
        emit(state.copyWith(currentState: StateEnum.start));
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }
}
