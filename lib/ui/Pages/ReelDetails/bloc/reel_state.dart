import 'package:flutter/cupertino.dart';
import 'package:hashi/main_sdk/apis/Comment/models/CommentModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:video_player/video_player.dart';

class ReelState {
  StateEnum currentState;

  String errorMessage;
  List<MediaModel> Reels;
  PaginationModel? ReelsPagination;
  bool? ReelViewersLoading;
  List<UserModel>? ReelViewers;
  PaginationModel? ReelViewersPagination;
  bool? ReelLikesLoading;
  List<UserModel>? ReelLikes;
  PaginationModel? ReelLikesPagination;
  StateEnum? ReelCommentsState;
  List<CommentModel>? ReelComments;
  PaginationModel? ReelCommentsPagination;
  bool? LoadingUpdate;

  PageController? pageController;
  ReelState({
    this.currentState = StateEnum.loading,
    this.errorMessage = '',
    this.Reels = const [],
    this.ReelsPagination = null,
    this.ReelViewersLoading = false,
    this.ReelViewers = const [],
    this.ReelViewersPagination = null,
    this.ReelLikesLoading = false,
    this.ReelLikes = const [],
    this.ReelLikesPagination = null,
    this.ReelCommentsState = StateEnum.loading,
    this.ReelComments = const [],
    this.ReelCommentsPagination = null,
    this.LoadingUpdate = false,
  });

  ReelState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    List<MediaModel>? Reels,
    PaginationModel? ReelsPagination,
    bool? ReelViewersLoading,
    List<UserModel>? ReelViewers,
    PaginationModel? ReelViewersPagination,
    bool? ReelLikesLoading,
    List<UserModel>? ReelLikes,
    PaginationModel? ReelLikesPagination,
    StateEnum? ReelCommentsState,
    List<CommentModel>? ReelComments,
    PaginationModel? ReelCommentsPagination,
    bool? LoadingUpdate,
  }) {
    return ReelState(
        currentState: currentState ?? this.currentState,
        Reels: Reels ?? this.Reels,
        errorMessage: errorMessage ?? this.errorMessage,
        ReelsPagination: ReelsPagination ?? this.ReelsPagination,
        ReelViewersLoading: ReelViewersLoading ?? this.ReelViewersLoading,
        ReelViewers: ReelViewers ?? this.ReelViewers,
        ReelViewersPagination:
            ReelViewersPagination ?? this.ReelViewersPagination,
        ReelLikesLoading: ReelLikesLoading ?? this.ReelLikesLoading,
        ReelLikes: ReelLikes ?? this.ReelLikes,
        ReelLikesPagination: ReelLikesPagination ?? this.ReelLikesPagination,
        ReelCommentsState: ReelCommentsState ?? this.ReelCommentsState,
        ReelComments: ReelComments ?? this.ReelComments,
        ReelCommentsPagination:
            ReelCommentsPagination ?? this.ReelCommentsPagination,
        LoadingUpdate: LoadingUpdate ?? this.LoadingUpdate);
  }
}
