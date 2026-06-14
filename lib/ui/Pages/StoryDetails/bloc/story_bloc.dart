import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/services/StoryApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/FollowApis.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/StoryDetails/bloc/story_event.dart';
import 'package:hashi/ui/Pages/StoryDetails/bloc/story_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class StoryBloc extends Bloc<StoryEvent, StoryState> {
  StoryBloc() : super(StoryState()) {
    on<getStories>(_getStories);
    on<setStoryViewed>(_setStoryViewed);
    on<getStoryViews>(_getStoryViews);
    on<removeStory>(_removeStory);
    on<Follow>(_Follow);
    on<UnFollow>(_UnFollow);
    on<EmitList>(_EmitList);
  }
  Future _removeStory(removeStory event, Emitter<StoryState> emit) async {
    ResponseState<MessageModel> _response =
        await StoryApi().RemoveStory(event.storyId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        Navigator.of(event.context).pop();
        state.stories.removeWhere((element) => element.id == event.storyId);
        UserModel user = LocalStorageService().loadUserModel()!;
        user.story_count = user.story_count! - 1;
        LocalStorageService().saveUserModel(user);
        if (state.stories.length == 0) {
          Navigator.of(event.context).pop();
        } else {
          emit(state.copyWith(stories: state.stories));
        }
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

  Future _setStoryViewed(setStoryViewed event, Emitter<StoryState> emit) async {
    ResponseState<MessageModel> _response =
        await StoryApi().ViewedStory(event.storyId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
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

  Future _getStoryViews(getStoryViews event, Emitter<StoryState> emit) async {
    emit(state.copyWith(
      storyViewersLoading: true,
    ));
    ResponseState<MessageModel> _response =
        await StoryApi().getStoryViews(event.storyId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> StoryViewers = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          StoryViewers.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel StoryViewersPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          storyViewers: StoryViewers,
          storyViewersPagination: StoryViewersPagination,
          storyViewersLoading: false,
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

  Future _getStories(getStories event, Emitter<StoryState> emit) async {
    if (event.users != null) {
      state.stories = event.users![event.index].stories ?? [];
      return;
    }
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await StoryApi().getStories(event.userId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<MediaModel> Stories = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Stories.add(MediaModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel StoriesPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        if (Stories.length == 0) {
          Navigator.of(event.context).pop();
        } else {
          emit(state.copyWith(
            stories: Stories,
            storiesPagination: StoriesPagination,
            currentState: StateEnum.Success,
          ));
        }
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  Future _Follow(Follow event, Emitter<StoryState> emit) async {
    state.stories
        .where(
      (el) => el.user!.id! == event.userId,
    )
        .forEach((element) {
      element.user!.following = true;
    });

    emit(state.copyWith(stories: state.stories));
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        state.stories
            .where(
          (el) => el.user!.id! == event.userId,
        )
            .forEach((element) {
          element.user!.following = true;
        });

        emit(state.copyWith(stories: state.stories));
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

  Future _UnFollow(UnFollow event, Emitter<StoryState> emit) async {
    state.stories
        .where(
      (el) => el.user!.id! == event.userId,
    )
        .forEach((element) {
      element.user!.following = true;
    });

    emit(state.copyWith(stories: state.stories));
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        state.stories
            .where(
          (el) => el.user!.id == event.userId,
        )
            .forEach((element) {
          element.user!.following = false;
        });

        emit(state.copyWith(stories: state.stories));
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

  void _EmitList(EmitList event, Emitter<StoryState> emit) {
    state.stories
        .where(
      (el) => el.user!.id! == event.userId,
    )
        .forEach((element) {
      element.user!.following = event.isFollow;
    });

    emit(state.copyWith(stories: state.stories));
  }
}

class FollwBloc extends Bloc<FollwEvent, FollowState> {
  FollwBloc() : super(FollowState()) {
    on<SetFollowing>(_SetFollowing);
    on<FollowE>(_Follow);
    on<UnFollowE>(_UnFollow);
  }
  Future _SetFollowing(SetFollowing event, Emitter<FollowState> emit) async {
    emit(state.copyWith(userFollowing: event.following, followLoading: false));
  }

  Future _Follow(FollowE event, Emitter<FollowState> emit) async {
    emit(state.copyWith(userFollowing: true, followLoading: true));
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        emit(state.copyWith(userFollowing: true, followLoading: false));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  Future _UnFollow(UnFollowE event, Emitter<FollowState> emit) async {
    emit(state.copyWith(userFollowing: false, followLoading: true));
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        emit(state.copyWith(userFollowing: false, followLoading: false));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }
}
