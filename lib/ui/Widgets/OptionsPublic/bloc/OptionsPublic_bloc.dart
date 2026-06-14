import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/FollowApis.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

import 'OptionsPublic_event.dart';
import 'OptionsPublic_state.dart';

class OptionsPublicBloc extends Bloc<OptionsPublicEvent, OptionsPublicState> {
  OptionsPublicBloc() : super(OptionsPublicState()) {
    on<Follow>(_Follow);
    on<UnFollow>(_UnFollow);
  }
  Future _Follow(Follow event, Emitter<OptionsPublicState> emit) async {
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        UserModel user = UserModel.fromJson(_res.data.data['user']);
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  Future _UnFollow(UnFollow event, Emitter<OptionsPublicState> emit) async {
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }
}
