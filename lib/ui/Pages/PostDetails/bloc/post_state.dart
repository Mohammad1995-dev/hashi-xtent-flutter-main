import 'package:hashi/main_sdk/apis/Comment/models/CommentModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class PostState {
  StateEnum currentState;

  String errorMessage;
  List<MediaModel> posts;
  MediaModel? postDetails;
  PaginationModel? postsPagination;
  bool? postLikesLoading;
  List<UserModel>? postLikes;
  PaginationModel? postLikesPagination;
  StateEnum? postCommentsLoading;
  List<CommentModel>? postComments;
  PaginationModel? postCommentsPagination;
  bool? LoadingUpdate;

  double AtSignUsersListHeight;
  double AtSignUsersListTopPostion;
  List<String>? usersList;
  List<String>? FilteredUsersList;
  String currentKey;
  PostState({
    this.AtSignUsersListHeight = 0,
    this.AtSignUsersListTopPostion = 148,
    this.usersList = const [
      'Amer',
      'Rasheed',
      'Ahmad',
      'Nour',
      'Obida',
      'Alaa',
      'Nader',
      'Jihad',
      'Rami'
    ],
    this.FilteredUsersList = const [
      'Amer',
      'Rasheed',
      'Ahmad',
      'Nour',
      'Obida',
      'Alaa',
      'Nader',
      'Jihad',
      'Rami'
    ],
    this.currentKey = "",
    this.currentState = StateEnum.loading,
    this.errorMessage = '',
    this.posts = const [],
    this.postDetails,
    this.postsPagination = null,
    this.postLikesLoading = false,
    this.postLikes = const [],
    this.postLikesPagination = null,
    this.postCommentsLoading = StateEnum.loading,
    this.postComments = const [],
    this.postCommentsPagination = null,
    this.LoadingUpdate = false,
  });

  PostState copyWith({
    double? AtSignUsersListHeight,
    double? AtSignUsersListTopPostion,
    List<String>? usersList,
    List<String>? FilteredUsersList,
    String? currentKey,
    StateEnum? currentState,
    String? errorMessage,
    List<MediaModel>? posts,
    MediaModel? postDetails,
    PaginationModel? postsPagination,
    bool? postLikesLoading,
    List<UserModel>? postLikes,
    PaginationModel? postLikesPagination,
    StateEnum? postCommentsLoading,
    List<CommentModel>? postComments,
    PaginationModel? postCommentsPagination,
    bool? LoadingUpdate,
  }) {
    return PostState(
      AtSignUsersListHeight:
          AtSignUsersListHeight ?? this.AtSignUsersListHeight,
      AtSignUsersListTopPostion:
          AtSignUsersListTopPostion ?? this.AtSignUsersListTopPostion,
      usersList: usersList ?? this.usersList,
      FilteredUsersList: FilteredUsersList ?? this.FilteredUsersList,
      currentKey: currentKey ?? this.currentKey,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      posts: posts ?? this.posts,
      postDetails: postDetails ?? this.postDetails,
      postsPagination: postsPagination ?? this.postsPagination,
      postLikesLoading: postLikesLoading ?? this.postLikesLoading,
      postLikes: postLikes ?? this.postLikes,
      postLikesPagination: postLikesPagination ?? this.postLikesPagination,
      postCommentsLoading: postCommentsLoading ?? this.postCommentsLoading,
      postComments: postComments ?? this.postComments,
      postCommentsPagination:
          postCommentsPagination ?? this.postCommentsPagination,
      LoadingUpdate: LoadingUpdate ?? this.LoadingUpdate,
    );
  }
}
