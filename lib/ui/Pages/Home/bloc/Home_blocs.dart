import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/Post/model/UpdatePostBody_model.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/services/StoryApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/reel/services/reelApis.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_events.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:path_provider/path_provider.dart';

class HomeBlocs extends Bloc<HomeEvents, HomeStates> {
  HomeBlocs() : super(HomeStates()) {
    on<Emit>(_emitEvent);
    on<SetAtSignUsersList>(_setAtSignListEvent);
    on<SetCurrentKey>(_setCurrentKeyEvent);
    on<FillFilteredUsersList>(_fillFilteredUsersListEvent);
    on<SetNotActivated>(_setNotActivatedEvent);
    on<SetNewsFeedIsEmpty>(_setNewsFeedIsEmpty);
    on<SetSomethingWrong>(_setSomethingWrong);

    on<GetStoriesFeed>(_getStoriesFeed);
    on<GetReelsFeed>(_getReelsFeed);
    on<GetSponsoredContent>(_getSponsoredContent);
    on<GetPostsFeed>(_getPostsFeed);

    on<likePost>(_likePost);
    on<unLikePost>(_unLikePost);
    on<EmitList>(_EmitList);
    on<removePost>(_removePost);
    on<UpdatePostEvent>(_UpdatePost);
  }
  void _emitEvent(Emit event, Emitter<HomeStates> emit) async {
    emit(state.copyWith(
      AtSignUsersListHeight: state.AtSignUsersListHeight,
      AtSignUsersListTopPostion: state.AtSignUsersListTopPostion,
      FilteredUsersList: state.FilteredUsersList,
      currentKey: state.currentKey,
    ));
  }

  void _atSignListRefreshEvent(
      AtSignListRefresh event, Emitter<HomeStates> emit) async {
    print("AtSignUsersListHeight is ${event.AtSignUsersListHeight}");
    emit(state.copyWith(
      AtSignUsersListHeight: event.AtSignUsersListHeight,
      AtSignUsersListTopPostion: event.AtSignUsersListTopPostion,
      FilteredUsersList: event.FilteredUsersList,
      currentKey: event.currentKey,
    ));
  }

  void _setAtSignListEvent(
      SetAtSignUsersList event, Emitter<HomeStates> emit) async {
    print("AtSignUsersListHeight is ${event.AtSignUsersListHeight}");
    emit(state.copyWith(
      AtSignUsersListHeight: event.AtSignUsersListHeight,
      AtSignUsersListTopPostion: event.AtSignUsersListTopPostion,
    ));
  }

  void _setCurrentKeyEvent(
      SetCurrentKey event, Emitter<HomeStates> emit) async {
    print("currentKey is ${event.currentKey}");
    emit(state.copyWith(
      currentKey: event.currentKey,
    ));
  }

  void _fillFilteredUsersListEvent(
      FillFilteredUsersList event, Emitter<HomeStates> emit) async {
    print("FilteredUsersList is ${event.FilteredUsersList}");
    emit(state.copyWith(
      FilteredUsersList: event.FilteredUsersList,
    ));
  }

  void _setNotActivatedEvent(
      SetNotActivated event, Emitter<HomeStates> emit) async {
    print("notActivated is ${event.notActivated}");
    emit(state.copyWith(
      notActivated: event.notActivated,
    ));
  }

  void _setNewsFeedIsEmpty(
      SetNewsFeedIsEmpty event, Emitter<HomeStates> emit) async {
    print("newsFeedIsEmpty is ${event.newsFeedIsEmpty}");
    emit(state.copyWith(
      newsFeedIsEmpty: event.newsFeedIsEmpty,
    ));
  }

  void _setSomethingWrong(
      SetSomethingWrong event, Emitter<HomeStates> emit) async {
    print("somethingWrong is ${event.somethingWrong}");
    emit(state.copyWith(
      somethingWrong: event.somethingWrong,
    ));
  }

  Future _getStoriesFeed(GetStoriesFeed event, Emitter<HomeStates> emit) async {
    if (state.StoryState == StateEnum.Success) {
      return;
    }
    emit(state.copyWith(StoryState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await StoryApi().getStoriesFeed(event.page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> Stories = [];
        if (_res.data.data['my_stories'] != null) {
          Stories.add(UserModel.fromJson(_res.data.data['my_stories']));
        }
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Stories.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel StoriesPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          Stories: Stories,
          StoriesPagination: StoriesPagination,
          StoryState: StateEnum.Success,
        ));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, StoryState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(StoryState: StateEnum.start));
    }
  }

  Future _getReelsFeed(GetReelsFeed event, Emitter<HomeStates> emit) async {
    if (state.ReelState == StateEnum.Success) {
      return;
    }
    if (event.page == 0) {
      state.Posts.add(MediaModel(id: -1)); //to show reel in this index
      event.page = 1;
    }
    //emit(state.copyWith(ReelState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await ReelApi().GetReelsFeed(event.page);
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

        emit(state.copyWith(
          Reels: Reels,
          ReelsPagination: ReelsPagination,
          ReelState: StateEnum.Success,
        ));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, ReelState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(ReelState: StateEnum.start));
    }
  }

  Future _getPostsFeed(GetPostsFeed event, Emitter<HomeStates> emit) async {
    if (state.PostState == StateEnum.Success) {
      return;
    }
    List<MediaModel> Posts = [];
    if (event.page > 1) {
      Posts.addAll(state.Posts);
      emit(state.copyWith(NewPostState: StateEnum.loading));
    } else {
      emit(state.copyWith(PostState: StateEnum.loading));
    }
    ResponseState<MessageModel> _response =
        await PostApi().getPostsFeed(event.page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          MediaModel media = MediaModel.fromJson(_res.data.data['list'][i]);
          if (media.attachments != null && media.attachments!.length > 0) {
            for (var j = 0; j < media.attachments!.length; j++) {
              if (media.attachments![j].type == "VIDEO") {
                media.attachments![j].width = 225;
                media.attachments![j].height = 310;
                /*media.attachments![j].preview = getNewPreview(
                    media.attachments![j].preview!,
                    double.parse(media.attachments![j].width.toString()),
                    double.parse(media.attachments![j].height.toString()));
                await getImage(url: media.attachments![j].preview!);*/
              }
              double mdw = MediaQuery.of(event.context).size.width;
              media.attachments![j].height =
                  (double.parse(media.attachments![j].height.toString()) *
                          (mdw - 28)) /
                      double.parse(media.attachments![j].width.toString());
            }
          }

          Posts.add(media);
        }
        PaginationModel PostsPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);
        emit(state.copyWith(
          Posts: Posts,
          PostsPagination: PostsPagination,
          PostState: StateEnum.Success,
          NewPostState: StateEnum.Success,
        ));
      } else {
        emit(state.copyWith(
          errorMessage: _res.data.message,
          PostState: StateEnum.start,
          NewPostState: StateEnum.Success,
        ));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(
        PostState: StateEnum.start,
        NewPostState: StateEnum.Success,
      ));
    }
  }

  Future<File> getImage({required String url}) async {
    /// Get Image from server
    final Response res = await Dio().get<List<int>>(
      url,
      options: Options(
        responseType: ResponseType.bytes,
      ),
    );

    /// Get App local storage
    final Directory appDir = await getApplicationDocumentsDirectory();

    /// Generate Image Name
    final String imageName = url.split('/').last;

    /// Create Empty File in app dir & fill with new image
    final File file = File(appDir.path + imageName);

    file.writeAsBytesSync(res.data as List<int>);

    return file;
  }

  Future _getSponsoredContent(
      GetSponsoredContent event, Emitter<HomeStates> emit) async {
    if (state.SponsoredContentState == StateEnum.Success) {
      return;
    }
    List<MediaModel> SponsoredContent = [];
    if (event.page > 1) {
      SponsoredContent.addAll(state.SponsoredContent);
      emit(state.copyWith(NewSponsoredContentState: StateEnum.loading));
    } else {
      emit(state.copyWith(SponsoredContentState: StateEnum.loading));
    }
    ResponseState<MessageModel> _response =
        await PostApi().getSponsoredContent(event.page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        for (var i = 0; i < _res.data.data['content'].length; i++) {
          print(_res.data.data['content'][i]);
          SponsoredContent.add(
              MediaModel.fromJson(_res.data.data['content'][i]));
          print("AtSignUsersListHeight is ${SponsoredContent}");
        }
        PaginationModel SponsoredContentPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);
        emit(state.copyWith(
          SponsoredContent: SponsoredContent,
          SponsoredContentPagination: SponsoredContentPagination,
          SponsoredContentState: StateEnum.Success,
          NewSponsoredContentState: StateEnum.Success,
        ));
      } else {
        emit(state.copyWith(
          errorMessage: _res.data.message,
          SponsoredContentState: StateEnum.start,
          NewSponsoredContentState: StateEnum.Success,
        ));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(
        SponsoredContentState: StateEnum.start,
        NewSponsoredContentState: StateEnum.Success,
      ));
    }
  }

  Future _likePost(likePost event, Emitter<HomeStates> emit) async {
    state.Posts.firstWhere((element) => element.id == event.PostId).liked =
        true;
    emit(state.copyWith(Posts: state.Posts));
    ResponseState<MessageModel> _response =
        await PostApi().LikePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        MediaModel post = MediaModel.fromJson(_res.data.data['post']);
        if (post.attachments != null && post.attachments!.length > 0) {
          for (var j = 0; j < post.attachments!.length; j++) {
            if (post.attachments![j].type == "VIDEO") {
              post.attachments![j].width = 225;
              post.attachments![j].height = 310;
            }
            double mdw = MediaQuery.of(event.context).size.width;
            post.attachments![j].height =
                (double.parse(post.attachments![j].height.toString()) *
                        (mdw - 28)) /
                    double.parse(post.attachments![j].width.toString());
          }
        }
        MediaModel old =
            state.Posts.firstWhere((element) => element.id == event.PostId);
        int index = state.Posts.indexOf(old);
        state.Posts[index] = post;

        emit(state.copyWith(Posts: state.Posts));
      } else {
        emit(state.copyWith(errorMessage: _res.data.message));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  Future _unLikePost(unLikePost event, Emitter<HomeStates> emit) async {
    state.Posts.firstWhere((element) => element.id == event.PostId).liked =
        false;
    emit(state.copyWith(Posts: state.Posts));
    ResponseState<MessageModel> _response =
        await PostApi().UnlikePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            false;

        MediaModel post = MediaModel.fromJson(_res.data.data['post']);
        if (post.attachments != null && post.attachments!.length > 0) {
          for (var j = 0; j < post.attachments!.length; j++) {
            if (post.attachments![j].type == "VIDEO") {
              post.attachments![j].width = 225;
              post.attachments![j].height = 310;
            }
            double mdw = MediaQuery.of(event.context).size.width;
            post.attachments![j].height =
                (double.parse(post.attachments![j].height.toString()) *
                        (mdw - 28)) /
                    double.parse(post.attachments![j].width.toString());
          }
        }

        MediaModel old =
            state.Posts.firstWhere((element) => element.id == event.PostId);
        int index = state.Posts.indexOf(old);
        state.Posts[index] = post;

        emit(state.copyWith(Posts: state.Posts));
      } else {
        emit(state.copyWith(
          errorMessage: _res.data.message,
        ));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  void _EmitList(EmitList event, Emitter<HomeStates> emit) {
    state.Reels.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = event.isFollow;
    });
    state.Posts.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = event.isFollow;
    });
    emit(state.copyWith(Reels: state.Reels, Posts: state.Posts));
  }

  Future _removePost(removePost event, Emitter<HomeStates> emit) async {
    ResponseState<MessageModel> _response =
        await PostApi().DeletePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.Posts.removeWhere((element) => element.id == event.PostId);
        emit(state.copyWith(Posts: state.Posts));
      } else {
        emit(state.copyWith(
          errorMessage: _res.data.message,
        ));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  Future<void> _UpdatePost(
      UpdatePostEvent event, Emitter<HomeStates> emit) async {
    emit(state.copyWith(LoadingUpdate: true));

    UpdatePostBody_model bodyModel = UpdatePostBody_model(
        id: event.PostId.toString(),
        content: event.caption,
        mentions: event.Mentions,
        tags: event.Tags);
    ResponseState<MessageModel> _response =
        await PostApi().UpdatePost(bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        MediaModel post = MediaModel.fromJson(_res.data.data['post']);
        MediaModel old =
            state.Posts.firstWhere((element) => element.id == event.PostId);
        int index = state.Posts.indexOf(old);
        state.Posts[index] = post;
        emit(state.copyWith(Posts: state.Posts));
        Navigator.pop(event.context);
        Fluttertoast.showToast(
            msg: getLang(event.context, LangKey.PostUpdatedSuccessfully));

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
}

String getNewPreview(String url, double w, double h) {
  double newWidth = w;
  double newHeight = h;
  double i = 2;
  while (newWidth * newHeight > 70000) {
    newWidth = w / i;
    newHeight = h / i;
    i += 0.5;
  }
  String newUrl = url.replaceAll(
      "tr=w-225,h-310",
      "tr=w-" +
          newWidth.toStringAsFixed(0) +
          ",h-" +
          newHeight.toStringAsFixed(0));
  return newUrl;
}
