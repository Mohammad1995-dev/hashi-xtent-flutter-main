import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/SetNewPassword/services/SetNewPassApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SetNewPasswordPage/bloc/SetNewPassword_events.dart';
import 'package:hashi/ui/Pages/SetNewPasswordPage/bloc/SetNewPassword_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class SetNewPasswordBlocs
    extends Bloc<SetNewPasswordEvents, SetNewPasswordStates> {
  SetNewPasswordBlocs() : super(SetNewPasswordStates()) {
    on<Animate>(_animatEvent);
    on<setNewPassEvent>(_setNewPassEvent);
  }

  FutureOr<void> _animatEvent(
      Animate event, Emitter<SetNewPasswordStates> emit) async {
    await Future.delayed(
      const Duration(milliseconds: 50),
      () {
        emit(SetNewPasswordStates(animateHeight: 0));
      },
    );
    print(state.animateHeight);
  }

  void _setNewPassEvent(
      setNewPassEvent event, Emitter<SetNewPasswordStates> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await SetNewPassApi().SetNewPassword(event.body_model);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /* UserModel user = UserModel.fromJson(_res.data.data['user']);
        LocalStorageService().loginType = user.type;
        LocalStorageService().token = "Bearer " + _res.data.data['token'];
        AppLoginType.type = user.type.toString();*/
        Navigator.pushNamedAndRemoveUntil(
          event.context,
          Routes.signIn,
          (route) => false,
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
