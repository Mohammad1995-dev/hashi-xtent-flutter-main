import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class StoryState {
  StateEnum currentState;

  String errorMessage;
  List<MediaModel> stories;
  PaginationModel? storiesPagination;
  bool? storyViewersLoading;
  List<UserModel>? storyViewers;
  PaginationModel? storyViewersPagination;
  StoryState({
    this.currentState = StateEnum.loading,
    this.errorMessage = '',
    this.stories = const [],
    this.storiesPagination = null,
    this.storyViewersLoading = false,
    this.storyViewers = const [],
    this.storyViewersPagination = null,
  });

  StoryState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    List<MediaModel>? stories,
    PaginationModel? storiesPagination,
    bool? storyViewersLoading,
    List<UserModel>? storyViewers,
    PaginationModel? storyViewersPagination,
  }) {
    return StoryState(
      currentState: currentState ?? this.currentState,
      stories: stories ?? this.stories,
      errorMessage: errorMessage ?? this.errorMessage,
      storiesPagination: storiesPagination ?? this.storiesPagination,
      storyViewersLoading: storyViewersLoading ?? this.storyViewersLoading,
      storyViewers: storyViewers ?? this.storyViewers,
      storyViewersPagination:
          storyViewersPagination ?? this.storyViewersPagination,
    );
  }
}

class FollowState {
  bool? userFollowing;
  bool? followLoading;
  FollowState({
    this.userFollowing = false,
    this.followLoading = false,
  });

  FollowState copyWith({
    bool? userFollowing,
    bool? followLoading,
  }) {
    return FollowState(
      userFollowing: userFollowing ?? this.userFollowing,
      followLoading: followLoading ?? this.followLoading,
    );
  }
}
