import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Comment/models/CommentModel.dart';
import 'package:hashi/main_sdk/apis/Comment/services/CommentApis.dart';
import 'package:hashi/main_sdk/apis/Post/model/UpdatePostBody_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/reel/services/reelApis.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/FollowApis.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

import 'reel_event.dart';
import 'reel_state.dart';

class ReelBloc extends Bloc<ReelEvent, ReelState> {
  ReelBloc() : super(ReelState()) {
    on<getReelsByUser>(_getReelsByUser);
    on<getReels>(_getReels);
    on<setReelViewed>(_setReelViewed);
    on<getReelViews>(_getReelViews);
    on<removeReel>(_removeReel);
    on<getReelLikes>(_getReelLikes);
    on<likeReel>(_likeReel);
    on<unlikeReel>(_unlikeReel);
    on<UpdateReelEvent>(_UpdateReel);
    on<createComment>(_createComment);
    on<updateComment>(_updateComment);
    on<getReelComments>(_getReelComments);
    on<likeComment>(_likeComment);
    on<unlikeComment>(_unlikeComment);
    on<removeComment>(_removeComment);
    on<Follow>(_Follow);
    on<UnFollow>(_UnFollow);
    on<EmitList>(_EmitList);
  }
  Future _removeReel(removeReel event, Emitter<ReelState> emit) async {
    ResponseState<MessageModel> _response =
        await ReelApi().DeleteReel(event.ReelId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        Navigator.of(event.context).pop();
        state.Reels.removeWhere((element) => element.id == event.ReelId);
        UserModel user = LocalStorageService().loadUserModel()!;
        LocalStorageService().saveUserModel(user);
        if (state.Reels.length == 0) {
          Navigator.of(event.context).pop();
        } else {
          emit(state.copyWith(Reels: state.Reels));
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

  Future _setReelViewed(setReelViewed event, Emitter<ReelState> emit) async {
    ResponseState<MessageModel> _response =
        await ReelApi().ViewedReel(event.ReelId);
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

  Future _getReelViews(getReelViews event, Emitter<ReelState> emit) async {
    emit(state.copyWith(
      ReelViewersLoading: true,
    ));
    ResponseState<MessageModel> _response =
        await ReelApi().getReelViews(event.ReelId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> ReelViewers = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          ReelViewers.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel ReelViewersPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          ReelViewers: ReelViewers,
          ReelViewersPagination: ReelViewersPagination,
          ReelViewersLoading: false,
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

  Future _getReelsByUser(getReelsByUser event, Emitter<ReelState> emit) async {
    if (state.currentState == StateEnum.Success) {
      return;
    }
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await ReelApi().getReelsByUser(event.userId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<MediaModel> Reels = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Reels.add(MediaModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel ReelsPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        if (Reels.length == 0) {
          Navigator.of(event.context).pop();
        } else {
          emit(state.copyWith(
            Reels: Reels,
            ReelsPagination: ReelsPagination,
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

  Future _getReels(getReels event, Emitter<ReelState> emit) async {
    // if (state.currentState == StateEnum.Success) {
    //   return;
    // }
    //emit(state.copyWith(currentState: StateEnum.loading));
    if (event.Reels != null&&event.myProfile) {
      //state.vControllers!.addAll(vControllers);
      emit(state.copyWith(
        Reels: event.Reels,
        currentState: StateEnum.Success,
      ));
      return;
    }
    List<MediaModel> Reels = [];
    if (event.Page > 1) {
      Reels.addAll(state.Reels);
    } else {
      emit(state.copyWith(currentState: StateEnum.loading));
    }
    ResponseState<MessageModel> _response =
        await ReelApi().getAllReels(event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Reels.add(MediaModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel ReelsPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);
        emit(state.copyWith(
          Reels: Reels,
          ReelsPagination: ReelsPagination,
          currentState: StateEnum.Success,
        ));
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

  FutureOr<void> _UpdateReel(
      UpdateReelEvent event, Emitter<ReelState> emit) async {
    emit(state.copyWith(LoadingUpdate: true));

    UpdatePostBody_model bodyModel = UpdatePostBody_model(
        id: event.ReelId.toString(),
        content: event.caption,
        mentions: event.Mentions,
        tags: event.Tags);
    var x = bodyModel.toJson();
    print(x);
    ResponseState<MessageModel> _response =
        await ReelApi().UpdateReel(bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        MediaModel Reel = MediaModel.fromJson(_res.data.data['reel']);
        MediaModel old =
            state.Reels.firstWhere((element) => element.id == event.ReelId);
        int index = state.Reels.indexOf(old);
        state.Reels[index] = Reel;
        emit(state.copyWith(Reels: state.Reels));
        Navigator.pop(event.context);

        Fluttertoast.showToast(
            msg: getLang(event.context, LangKey.ReelUpdatedSuccessfully));

        emit(state.copyWith(LoadingUpdate: false));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, LoadingUpdate: false));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(LoadingUpdate: false));
    }
  }

  Future _likeReel(likeReel event, Emitter<ReelState> emit) async {
    state.Reels.firstWhere((element) => element.id == event.ReelId).liked =
        true;
    emit(state.copyWith(Reels: state.Reels));
    ResponseState<MessageModel> _response =
        await ReelApi().LikeReel(event.ReelId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        MediaModel Reel = MediaModel.fromJson(_res.data.data['reel']);
        MediaModel old =
            state.Reels.firstWhere((element) => element.id == event.ReelId);
        int index = state.Reels.indexOf(old);
        state.Reels[index] = Reel;

        emit(state.copyWith(Reels: state.Reels));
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

  Future _unlikeReel(unlikeReel event, Emitter<ReelState> emit) async {
    state.Reels.firstWhere((element) => element.id == event.ReelId).liked =
        false;
    emit(state.copyWith(Reels: state.Reels));
    ResponseState<MessageModel> _response =
        await ReelApi().UnlikeReel(event.ReelId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        MediaModel Reel = MediaModel.fromJson(_res.data.data['reel']);
        MediaModel old =
            state.Reels.firstWhere((element) => element.id == event.ReelId);
        int index = state.Reels.indexOf(old);
        state.Reels[index] = Reel;

        emit(state.copyWith(Reels: state.Reels));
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

  Future _getReelLikes(getReelLikes event, Emitter<ReelState> emit) async {
    emit(state.copyWith(
      ReelLikesLoading: true,
    ));
    ResponseState<MessageModel> _response =
        await ReelApi().getReelLikes(event.ReelId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> ReelLikes = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          ReelLikes.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel ReelLikesPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          ReelLikes: ReelLikes,
          ReelLikesPagination: ReelLikesPagination,
          ReelLikesLoading: false,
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

  Future _getReelComments(
      getReelComments event, Emitter<ReelState> emit) async {
    if (state.ReelCommentsState == StateEnum.Success) {
      return;
    }
    emit(state.copyWith(
      ReelCommentsState: StateEnum.loading,
    ));
    ResponseState<MessageModel> _response =
        await CommentApi().getComments(event.ReelId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<CommentModel> ReelComments = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          ReelComments.add(CommentModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel ReelCommentsPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          ReelComments: ReelComments,
          ReelCommentsPagination: ReelCommentsPagination,
          ReelCommentsState: StateEnum.Success,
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

  Future _createComment(createComment event, Emitter<ReelState> emit) async {
    ResponseState<MessageModel> _response =
        await CommentApi().CreateComment(event.ReelId, event.comment);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        CommentModel comment = CommentModel.fromJson(_res.data.data["comment"]);
        state.ReelComments?.add(comment);
        if (state.Reels.any((el) => el.id == event.ReelId)) {
          final reel = state.Reels.firstWhere((el) => el.id == event.ReelId);
          reel.comments_count = (reel.comments_count ?? 0) + 1;
        }
        emit(state.copyWith(ReelComments: state.ReelComments));
        FocusManager.instance.primaryFocus?.unfocus();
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

  Future _updateComment(updateComment event, Emitter<ReelState> emit) async {
    ResponseState<MessageModel> _response =
        await CommentApi().UpdateComment(event.commentId, event.comment);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.ReelComments
            ?.where((element) => element.id == event.commentId)
            .first
            .comment = event.comment;
        emit(state.copyWith(ReelComments: state.ReelComments));
        FocusManager.instance.primaryFocus?.unfocus();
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

  Future _likeComment(likeComment event, Emitter<ReelState> emit) async {
    state.ReelComments!
        .where((element) => element.id == event.commentId)
        .first
        .liked = true;
    state.ReelComments!
        .where((element) => element.id == event.commentId)
        .first
        .likes_count = state.ReelComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count! +
        1;
    emit(state.copyWith(ReelComments: state.ReelComments));
    ResponseState<MessageModel> _response =
        await CommentApi().LikeComment(event.commentId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.ReelComments!
            .where((element) => element.id == event.commentId)
            .first
            .liked = true;
        state.ReelComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count = state.ReelComments!
                .where((element) => element.id == event.commentId)
                .first
                .likes_count! +
            1;
        emit(state.copyWith(ReelComments: state.ReelComments));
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

  Future _unlikeComment(unlikeComment event, Emitter<ReelState> emit) async {
    state.ReelComments!
        .where((element) => element.id == event.commentId)
        .first
        .liked = false;
    state.ReelComments!
        .where((element) => element.id == event.commentId)
        .first
        .likes_count = state.ReelComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count! -
        1;
    emit(state.copyWith(ReelComments: state.ReelComments));
    ResponseState<MessageModel> _response =
        await CommentApi().UnlikeComment(event.commentId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.ReelComments!
            .where((element) => element.id == event.commentId)
            .first
            .liked = false;
        state.ReelComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count = state.ReelComments!
                .where((element) => element.id == event.commentId)
                .first
                .likes_count! -
            1;
        emit(state.copyWith(ReelComments: state.ReelComments));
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

  Future _removeComment(removeComment event, Emitter<ReelState> emit) async {
    ResponseState<MessageModel> _response =
        await CommentApi().RemoveComment(event.commentId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.ReelComments!
            .removeWhere((element) => element.id == event.commentId);
        state.Reels.firstWhere((el) => el.id == event.ReelId).comments_count =
            state.Reels.firstWhere((el) => el.id == event.ReelId)
                    .comments_count! -
                1;
        emit(state.copyWith(ReelComments: state.ReelComments));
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

  Future _Follow(Follow event, Emitter<ReelState> emit) async {
    state.Reels.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = true;
    });

    emit(state.copyWith(Reels: state.Reels));
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        state.Reels.where(
          (el) => el.user!.id! == event.userId,
        ).forEach((element) {
          element.user!.following = true;
        });

        emit(state.copyWith(Reels: state.Reels));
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

  Future _UnFollow(UnFollow event, Emitter<ReelState> emit) async {
    state.Reels.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = false;
    });

    emit(state.copyWith(Reels: state.Reels));
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        state.Reels.where(
          (el) => el.user!.id == event.userId,
        ).forEach((element) {
          element.user!.following = false;
        });

        emit(state.copyWith(Reels: state.Reels));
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

  void _EmitList(EmitList event, Emitter<ReelState> emit) {
    state.Reels.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = event.isFollow;
    });

    emit(state.copyWith(Reels: state.Reels));
  }
}
