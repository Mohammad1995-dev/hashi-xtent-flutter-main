import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/services/StoryApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/reel/services/reelApis.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/FollowApis.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

import 'InteractiveList_event.dart';
import 'InteractiveList_state.dart';

class InteractiveListBloc
    extends Bloc<InteractiveListEvent, InteractiveListState> {
  InteractiveListBloc() : super(InteractiveListState()) {
    on<getInteractiveList>(_getLikes);
    on<Follow>(_Follow);
    on<UnFollow>(_UnFollow);
  }

  Future _getLikes(
      getInteractiveList event, Emitter<InteractiveListState> emit) async {
    emit(state.copyWith(
      currentState: StateEnum.loading,
    ));
    ResponseState<MessageModel> _response;
    if (event.mediaType == MediaTypes.post) //post
    {
      _response = await PostApi().getPostLikes(event.ContentId, event.Page);
    } else if (event.mediaType == MediaTypes.reel) //reel

    {
      if (event.isView)
        _response = await ReelApi().getReelViews(event.ContentId, event.Page);
      else
        _response = await ReelApi().getReelLikes(event.ContentId, event.Page);
    } else //story
      _response = await StoryApi().getStoryViews(event.ContentId, event.Page);

    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> Likes = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Likes.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel LikesPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          LikesList: Likes,
          LikesPagination: LikesPagination,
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

  Future _Follow(Follow event, Emitter<InteractiveListState> emit) async {
    state.LikesList!
        .firstWhere(
          (el) => el.id! == event.userId,
        )
        .following = true;
    emit(state.copyWith(LikesList: state.LikesList));
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        UserModel user = UserModel.fromJson(_res.data.data['user']);
        UserModel old = state.LikesList!.firstWhere(
          (el) => el.id! == user.id,
        );
        int index = state.LikesList!.indexOf(old);
        state.LikesList![index] = user;

        emit(state.copyWith(LikesList: state.LikesList));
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

  Future _UnFollow(UnFollow event, Emitter<InteractiveListState> emit) async {
    state.LikesList!
        .firstWhere(
          (el) => el.id! == event.userId,
        )
        .following = false;
    emit(state.copyWith(LikesList: state.LikesList));
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);
        UserModel old = state.LikesList!.firstWhere(
          (el) => el.id! == user.id,
        );
        int index = state.LikesList!.indexOf(old);
        state.LikesList![index] = user;

        emit(state.copyWith(LikesList: state.LikesList));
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
