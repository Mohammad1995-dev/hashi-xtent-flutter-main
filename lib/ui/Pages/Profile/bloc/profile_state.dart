import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class ProfileState {
  StateEnum currentState;

  List<MediaModel> Reels;
  PaginationModel? ReelsPagination;

  StateEnum ReelState;
  String errorMessage;
  List<MediaModel> Posts;
  int? likes;
  int? views;
  PaginationModel? PostsPagination;
  bool? PostLikesLoading;
  List<UserModel>? PostLikes;
  PaginationModel? PostViewersPagination;
  bool? LoadingUpdate;
  StateEnum? LoadingPosts;
  StateEnum? NewPostState;
  List<AttachmentResModel>? Gallery;
  PaginationModel? GalleryPagination;
  StateEnum? LoadingGallery;
  StateEnum? NewGalleryState;
  StateEnum? NewReelState;

  double AtSignUsersListHeight;
  double AtSignUsersListTopPostion;
  List<String>? usersList;
  List<String>? FilteredUsersList;
  String currentKey;
  UserModel? user;
  ProfileState(
      {this.AtSignUsersListHeight = 0,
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
      this.Posts = const [],
      this.likes,
      this.views,
      this.PostsPagination = null,
      this.PostLikesLoading = false,
      this.PostLikes = const [],
      this.PostViewersPagination = null,
      this.LoadingUpdate = false,
      this.ReelState = StateEnum.loading,
      this.Reels = const [],
      this.ReelsPagination = null,
      this.LoadingPosts = StateEnum.loading,
      this.NewPostState = StateEnum.start,
      this.user = null,
      this.Gallery = const [],
      this.GalleryPagination = null,
      this.LoadingGallery = StateEnum.loading,
      this.NewGalleryState = StateEnum.start,
      this.NewReelState = StateEnum.start});

  ProfileState copyWith({
    double? AtSignUsersListHeight,
    double? AtSignUsersListTopPostion,
    List<String>? usersList,
    List<String>? FilteredUsersList,
    String? currentKey,
    StateEnum? currentState,
    String? errorMessage,
    List<MediaModel>? Posts,
    int? likes,
    int? views,
    PaginationModel? PostsPagination,
    bool? PostLikesLoading,
    List<UserModel>? PostLikes,
    PaginationModel? PostViewersPagination,
    bool? LoadingUpdate,
    StateEnum? ReelState,
    List<MediaModel>? Reels,
    PaginationModel? ReelsPagination,
    UserModel? user,
    StateEnum? LoadingPosts,
    StateEnum? NewPostState,
    List<AttachmentResModel>? Gallery,
    PaginationModel? GalleryPagination,
    StateEnum? LoadingGallery,
    StateEnum? NewReelState,
    StateEnum? NewGalleryState,
  }) {
    return ProfileState(
        AtSignUsersListHeight:
            AtSignUsersListHeight ?? this.AtSignUsersListHeight,
        AtSignUsersListTopPostion:
            AtSignUsersListTopPostion ?? this.AtSignUsersListTopPostion,
        usersList: usersList ?? this.usersList,
        FilteredUsersList: FilteredUsersList ?? this.FilteredUsersList,
        currentKey: currentKey ?? this.currentKey,
        currentState: currentState ?? this.currentState,
        Posts: Posts ?? this.Posts,
        errorMessage: errorMessage ?? this.errorMessage,
        likes: likes ?? this.likes,
        views: views ?? this.views,
        PostsPagination: PostsPagination ?? this.PostsPagination,
        PostLikesLoading: PostLikesLoading ?? this.PostLikesLoading,
        PostLikes: PostLikes ?? this.PostLikes,
        PostViewersPagination:
            PostViewersPagination ?? this.PostViewersPagination,
        LoadingUpdate: LoadingUpdate ?? this.LoadingUpdate,
        ReelState: ReelState ?? this.ReelState,
        Reels: Reels ?? this.Reels,
        ReelsPagination: ReelsPagination ?? this.ReelsPagination,
        user: user ?? this.user,
        LoadingPosts: LoadingPosts ?? this.LoadingPosts,
        Gallery: Gallery ?? this.Gallery,
        GalleryPagination: GalleryPagination ?? this.GalleryPagination,
        LoadingGallery: LoadingGallery ?? this.LoadingGallery,
        NewPostState: NewPostState ?? this.LoadingPosts,
        NewGalleryState: NewGalleryState ?? this.NewGalleryState,
        NewReelState: NewReelState ?? this.NewReelState);
  }
}
