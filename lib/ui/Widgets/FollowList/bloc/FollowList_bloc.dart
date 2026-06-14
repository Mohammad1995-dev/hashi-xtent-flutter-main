import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/FollowApis.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

import 'FollowList_event.dart';
import 'FollowList_state.dart';

class FollowListBloc extends Bloc<FollowListEvent, FollowListState> {
  FollowListBloc() : super(FollowListState()) {
    on<getFollowList>(_getList);
    on<Follow>(_Follow);
    on<UnFollow>(_UnFollow);
  }

  Future _getList(getFollowList event, Emitter<FollowListState> emit) async {
    emit(state.copyWith(
      currentState: StateEnum.loading,
    ));
    ResponseState<MessageModel> _response;
    if (event.isFollowing) {
      _response = await FollowApi().GetFollowing(event.userId);
    } else
      _response = await FollowApi().GetFollowers(event.userId);

    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> Likes = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Likes.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel FollowPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          FollowList: Likes,
          FollowPagination: FollowPagination,
          currentState: StateEnum.Success,
        ));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      Navigator.of(event.context).pop();
    }
  }

  Future _Follow(Follow event, Emitter<FollowListState> emit) async {
    state.FollowList!
        .firstWhere(
          (el) => el.id! == event.userId,
        )
        .following = true;
    emit(state.copyWith(FollowList: state.FollowList));
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        UserModel user = UserModel.fromJson(_res.data.data['user']);
        UserModel old = state.FollowList!.firstWhere(
          (el) => el.id! == user.id,
        );
        int index = state.FollowList!.indexOf(old);
        state.FollowList![index] = user;

        emit(state.copyWith(FollowList: state.FollowList));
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

  Future _UnFollow(UnFollow event, Emitter<FollowListState> emit) async {
    state.FollowList!
        .firstWhere(
          (el) => el.id! == event.userId,
        )
        .following = false;
    emit(state.copyWith(FollowList: state.FollowList));
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);
        UserModel old = state.FollowList!.firstWhere(
          (el) => el.id! == user.id,
        );
        int index = state.FollowList!.indexOf(old);
        state.FollowList![index] = user;

        emit(state.copyWith(FollowList: state.FollowList));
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
