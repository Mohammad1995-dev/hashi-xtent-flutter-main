import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:image_picker/image_picker.dart';

class HomeStates {
  final ImagePicker picker = ImagePicker();
  XFile? pickedFile;
  PlatformFile? ImageInfo;
  List<TagModel> Tags = [];
  List<Map<String, dynamic>> imageList = [];
  final listKey = GlobalKey<AnimatedListState>();

  TextEditingController PostContentController =
      new TextEditingController(text: "");
  bool notActivated;
  bool newsFeedIsEmpty;
  bool somethingWrong;
  double AtSignUsersListHeight;
  double AtSignUsersListTopPostion;
  List<String>? usersList;
  List<String>? FilteredUsersList;
  String currentKey;
  bool? LoadingUpdate;

  String errorMessage;

  List<UserModel> Stories;
  PaginationModel? StoriesPagination;
  StateEnum StoryState;

  List<MediaModel> Reels;
  PaginationModel? ReelsPagination;
  StateEnum ReelState;

  List<MediaModel> Posts;
  PaginationModel? PostsPagination;
  StateEnum PostState;
  StateEnum NewPostState;

  List<MediaModel> SponsoredContent;
  PaginationModel? SponsoredContentPagination;
  StateEnum SponsoredContentState;
  StateEnum NewSponsoredContentState;

  HomeStates(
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
      this.notActivated = true,
      this.newsFeedIsEmpty = true,
      this.somethingWrong = true,
      this.Tags = const [],
      this.errorMessage = "",
      this.Stories = const [],
      this.StoriesPagination,
      this.StoryState = StateEnum.loading,
      this.Reels = const [],
      this.ReelsPagination,
      this.ReelState = StateEnum.loading,
      this.Posts = const [],
      this.PostsPagination,
      this.PostState = StateEnum.loading,
      this.NewPostState = StateEnum.start,
      this.SponsoredContent = const [],
      this.SponsoredContentPagination,
      this.SponsoredContentState = StateEnum.loading,
      this.NewSponsoredContentState = StateEnum.start,
      this.LoadingUpdate = false});

  HomeStates copyWith({
    double? AtSignUsersListHeight,
    double? AtSignUsersListTopPostion,
    List<String>? usersList,
    List<String>? FilteredUsersList,
    String? currentKey,
    bool? notActivated,
    bool? newsFeedIsEmpty,
    bool? somethingWrong,
    List<TagModel>? Tags,
    String? errorMessage,
    List<UserModel>? Stories,
    PaginationModel? StoriesPagination,
    StateEnum? StoryState,
    List<MediaModel>? Reels,
    PaginationModel? ReelsPagination,
    StateEnum? ReelState,
    List<MediaModel>? Posts,
    PaginationModel? PostsPagination,
    StateEnum? PostState,
    StateEnum? NewPostState,
    List<MediaModel>? SponsoredContent,
    PaginationModel? SponsoredContentPagination,
    StateEnum? SponsoredContentState,
    StateEnum? NewSponsoredContentState,
    bool? LoadingUpdate,
  }) {
    return HomeStates(
        AtSignUsersListHeight:
            AtSignUsersListHeight ?? this.AtSignUsersListHeight,
        AtSignUsersListTopPostion:
            AtSignUsersListTopPostion ?? this.AtSignUsersListTopPostion,
        usersList: usersList ?? this.usersList,
        FilteredUsersList: FilteredUsersList ?? this.FilteredUsersList,
        currentKey: currentKey ?? this.currentKey,
        notActivated: notActivated ?? this.notActivated,
        newsFeedIsEmpty: newsFeedIsEmpty ?? this.newsFeedIsEmpty,
        somethingWrong: somethingWrong ?? this.somethingWrong,
        Tags: Tags ?? this.Tags,
        errorMessage: errorMessage ?? this.errorMessage,
        Stories: Stories ?? this.Stories,
        StoriesPagination: StoriesPagination ?? this.StoriesPagination,
        StoryState: StoryState ?? this.StoryState,
        Reels: Reels ?? this.Reels,
        ReelsPagination: ReelsPagination ?? this.ReelsPagination,
        ReelState: ReelState ?? this.ReelState,
        Posts: Posts ?? this.Posts,
        PostsPagination: PostsPagination ?? this.PostsPagination,
        PostState: PostState ?? this.PostState,
        NewPostState: NewPostState ?? this.NewPostState,
        SponsoredContent: SponsoredContent ?? this.SponsoredContent,
        SponsoredContentPagination: SponsoredContentPagination ?? this.SponsoredContentPagination,
        SponsoredContentState: SponsoredContentState ?? this.SponsoredContentState,
        NewSponsoredContentState: NewSponsoredContentState ?? this.NewSponsoredContentState,
        LoadingUpdate: LoadingUpdate ?? this.LoadingUpdate);
  }
}
