import 'dart:ui';

import 'package:bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/bloc/local_event.dart';
import 'package:hashi/local_storage/bloc/local_state.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/user/service/UserApi.dart';

class LocalBloc extends Bloc<LocalEvent, ChangeLocalState> {
  LocalBloc() : super(ChangeLocalState(locale: Locale('en'))) {
    on<ChangeLocalEvent>(_changeLocalEvent);
  }

  void _changeLocalEvent(
      ChangeLocalEvent event, Emitter<ChangeLocalState> emit) async {
    LocalStorageService().language = event.languageCode;
    ResponseState<MessageModel> _response = await UserApi().UpdateLocale();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        emit(ChangeLocalState(locale: Locale(event.languageCode)));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }
}
