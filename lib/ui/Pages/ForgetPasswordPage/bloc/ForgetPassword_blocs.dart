import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/ResetPassword/services/ResetPasswordApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ForgetPasswordPage/bloc/ForgetPassword_events.dart';
import 'package:hashi/ui/Pages/ForgetPasswordPage/bloc/ForgetPassword_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class ForgetPasswordBlocs
    extends Bloc<ForgetPasswordEvents, ForgetPasswordStates> {
  ForgetPasswordBlocs() : super(ForgetPasswordStates()) {
    on<Animate>(_animatEvent);
    on<SetEmailEvent>(_setEmailEvent);
  }
  void _animatEvent(Animate event, Emitter<ForgetPasswordStates> emit) async {
    await Future.delayed(
      const Duration(milliseconds: 50),
      () {
        emit(ForgetPasswordStates(animateHeight: 0));
      },
    );
    print(state.animateHeight);
  }

  FutureOr<void> _setEmailEvent(
      SetEmailEvent event, Emitter<ForgetPasswordStates> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await ResetPasswordApi().ResetPassword(event.email!);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        //Navigator.pushNamed(event.context, Routes.mainPage);
        Navigator.pushNamed(
          event.context,
          Routes.otpVerification,
          arguments: IntArguments(
              OTPType: 3, Hash: _res.data.data["hash"], email: event.email!),
        );
        emit(state.copyWith(currentState: StateEnum.start));
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            InvalidFields: invalidFields,
            errorMessage: _res.data.message,
            currentState: StateEnum.start));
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
