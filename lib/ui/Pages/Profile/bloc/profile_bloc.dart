import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Post/model/UpdatePostBody_model.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/reel/services/reelApis.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/FollowApis.dart';
import 'package:hashi/main_sdk/apis/user/service/UserApi.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:path_provider/path_provider.dart';

import 'profile_event.dart';
import 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc() : super(ProfileState()) {
    on<Emit>(_emitEvent);
    on<SetAtSignUsersList>(_setAtSignListEvent);
    on<SetCurrentKey>(_setCurrentKeyEvent);
    on<FillFilteredUsersList>(_fillFilteredUsersListEvent);
    on<getPosts>(_getPosts);
    // on<setPostViewed>(_setPostViewed);
    on<getPostLikes>(_getPostLikes);
    on<removePost>(_removePost);
    on<likePost>(_likePost);
    on<unLikePost>(_unLikePost);
    on<UpdatePostEvent>(_UpdatePost);
    on<getReelsByUser>(_getReelsByUser);
    on<Follow>(_Follow);
    on<UnFollow>(_UnFollow);
    on<RefreshLoadUserData>(_refreshLoadUserData);
    on<LoadUserData>(_loadUserData);
    on<EmitList>(_EmitList);
    on<getGallery>(_getGallery);
    on<pinnPost>(_pinnPost);
  }
  void _emitEvent(Emit event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(
      AtSignUsersListHeight: state.AtSignUsersListHeight,
      AtSignUsersListTopPostion: state.AtSignUsersListTopPostion,
      FilteredUsersList: state.FilteredUsersList,
      currentKey: state.currentKey,
    ));
  }

  void _setAtSignListEvent(
      SetAtSignUsersList event, Emitter<ProfileState> emit) async {
    print("AtSignUsersListHeight is ${event.AtSignUsersListHeight}");
    emit(state.copyWith(
      AtSignUsersListHeight: event.AtSignUsersListHeight,
      AtSignUsersListTopPostion: event.AtSignUsersListTopPostion,
    ));
  }

  void _setCurrentKeyEvent(
      SetCurrentKey event, Emitter<ProfileState> emit) async {
    print("currentKey is ${event.currentKey}");
    emit(state.copyWith(
      currentKey: event.currentKey,
    ));
  }

  void _fillFilteredUsersListEvent(
      FillFilteredUsersList event, Emitter<ProfileState> emit) async {
    print("FilteredUsersList is ${event.FilteredUsersList}");
    emit(state.copyWith(
      FilteredUsersList: event.FilteredUsersList,
    ));
  }

  Future _removePost(removePost event, Emitter<ProfileState> emit) async {
    ResponseState<MessageModel> _response =
        await PostApi().DeletePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.Posts.removeWhere((element) => element.id == event.PostId);
        emit(state.copyWith(Posts: state.Posts));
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

  Future _likePost(likePost event, Emitter<ProfileState> emit) async {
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

  Future _unLikePost(unLikePost event, Emitter<ProfileState> emit) async {
    state.Posts.firstWhere((element) => element.id == event.PostId).liked =
        false;
    emit(state.copyWith(Posts: state.Posts));
    ResponseState<MessageModel> _response =
        await PostApi().UnlikePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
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
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

/*
  Future _setPostViewed(setPostViewed event, Emitter<ProfileState> emit) async {
    ResponseState<MessageModel> _response =
        await PostApi().ViewedPost(event.PostId);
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
*/
  Future _getPostLikes(getPostLikes event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(
      PostLikesLoading: true,
    ));
    ResponseState<MessageModel> _response =
        await PostApi().getPostLikes(event.PostId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> PostLikes = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          PostLikes.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel PostViewersPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          PostLikes: PostLikes,
          PostViewersPagination: PostViewersPagination,
          PostLikesLoading: false,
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

  Future _getPosts(getPosts event, Emitter<ProfileState> emit) async {
    if (state.LoadingPosts == StateEnum.Success) {
      return;
    }
    List<MediaModel> Posts = [];
    if (event.Page > 1) {
      Posts.addAll(state.Posts);
      emit(state.copyWith(NewPostState: StateEnum.loading));
    } else {
      emit(state.copyWith(LoadingPosts: StateEnum.loading));
    }
    ResponseState<MessageModel> _response =
        await PostApi().GetPosts(event.userId, event.Page);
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
        state.Posts = Posts;
        if (LocalStorageService().pinned != null &&
            event.userId == event.currentUserId) {
          bool isExist =
              state.Posts.any((e) => e.id == LocalStorageService().pinned);
          if (isExist) {
            MediaModel? pinnedPost = state.Posts.firstWhere(
                (e) => e.id == LocalStorageService().pinned);
            state.Posts.insert(0, pinnedPost);
            int oldPost = state.Posts.lastIndexWhere(
                (e) => e.id == LocalStorageService().pinned);
            state.Posts.removeAt(oldPost);
          }
        }
        emit(state.copyWith(
          Posts: state.Posts,
          likes: Posts.length > 0 ? Posts[0].likes_count : 0,
          views: Posts.length > 0 ? Posts[0].views_count : 0,
          PostsPagination: PostsPagination,
          LoadingPosts: StateEnum.Success,
          NewPostState: StateEnum.Success,
        ));
      } else {
        emit(state.copyWith(
          errorMessage: _res.data.message,
          LoadingPosts: StateEnum.start,
          NewPostState: StateEnum.start,
        ));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(
        LoadingPosts: StateEnum.start,
        NewPostState: StateEnum.start,
      ));
    }
  }

  Future _getGallery(getGallery event, Emitter<ProfileState> emit) async {
    if (state.LoadingGallery == StateEnum.Success) {
      return;
    }

    List<AttachmentResModel> Gallery = [];
    if (event.Page > 1) {
      Gallery.addAll(state.Gallery!);
      emit(state.copyWith(NewGalleryState: StateEnum.loading));
    } else {
      emit(state.copyWith(LoadingGallery: StateEnum.loading));
    }
    ResponseState<MessageModel> _response =
        await PostApi().GetGallery(event.userId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          Gallery.add(AttachmentResModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel GalleryPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
            Gallery: Gallery,
            GalleryPagination: GalleryPagination,
            LoadingGallery: StateEnum.Success,
            NewGalleryState: StateEnum.Success));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message,
            LoadingGallery: StateEnum.start,
            NewGalleryState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(
          LoadingGallery: StateEnum.start, NewGalleryState: StateEnum.start));
    }
  }

  FutureOr<void> _UpdatePost(
      UpdatePostEvent event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(LoadingUpdate: true));

    UpdatePostBody_model bodyModel = UpdatePostBody_model(
        id: event.PostId.toString(),
        content: event.caption,
        mentions: [],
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

  Future _getReelsByUser(
      getReelsByUser event, Emitter<ProfileState> emit) async {
    if (state.ReelState == StateEnum.Success) {
      return;
    }

    List<MediaModel> Reels = [];
    if (event.Page > 1) {
      Reels.addAll(state.Reels);
      emit(state.copyWith(NewReelState: StateEnum.loading));
    } else {
      emit(state.copyWith(ReelState: StateEnum.loading));
    }
    ResponseState<MessageModel> _response =
        await ReelApi().getReelsByUser(event.userId, event.Page);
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
            ReelState: StateEnum.Success,
            NewReelState: StateEnum.Success));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message,
            ReelState: StateEnum.start,
            NewReelState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(
          ReelState: StateEnum.start, NewReelState: StateEnum.start));
    }
  }

  bool isModalOpen(BuildContext context) {
    print(ModalRoute.of(context)?.settings.name);
    return ModalRoute.of(context)?.settings.name == '/modal-bottom-sheet';
  }

  Future _Follow(Follow event, Emitter<ProfileState> emit) async {
    state.Reels.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = true;
    });
    state.Posts.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = true;
    });

    state.user!.following = true;
    if (event.userId != event.currentUserId) {
      state.user!.followers_count = state.user!.followers_count! + 1;
    }
    emit(state.copyWith(
        Posts: state.Posts, Reels: state.Reels, user: state.user));
    ResponseState<MessageModel> _response =
        await FollowApi().Follow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        UserModel user = UserModel.fromJson(_res.data.data['user']);
        state.Reels.where(
          (el) => el.user!.id! == event.userId,
        ).forEach((element) {
          element.user!.following = true;
        });
        state.Posts.where(
          (el) => el.user!.id! == event.userId,
        ).forEach((element) {
          element.user!.following = true;
        });

        state.user!.following = user.following;
        /*if (event.userId != event.currentUserId) {
          state.user!.followers_count = state.user!.followers_count! + 1;
        }*/
        emit(state.copyWith(
            Posts: state.Posts, Reels: state.Reels, user: state.user));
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

  Future _UnFollow(UnFollow event, Emitter<ProfileState> emit) async {
    state.Reels.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = false;
    });
    state.Posts.where(
      (el) => el.user!.id! == event.userId,
    ).forEach((element) {
      element.user!.following = false;
    });
    state.user!.following = false;
/*
    if (event.userId != event.currentUserId) {
      state.user!.followers_count = state.user!.followers_count! - 1;
    }
    */
    emit(state.copyWith(
        Posts: state.Posts, Reels: state.Reels, user: state.user));
    ResponseState<MessageModel> _response =
        await FollowApi().UnFollow(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);

        state.Reels.where(
          (el) => el.user!.id! == event.userId,
        ).forEach((element) {
          element.user!.following = false;
        });
        state.Posts.where(
          (el) => el.user!.id! == event.userId,
        ).forEach((element) {
          element.user!.following = false;
        });
        state.user!.following = user.following;

        if (event.userId != event.currentUserId) {
          state.user!.followers_count = state.user!.followers_count! - 1;
        }
        emit(state.copyWith(
            Posts: state.Posts, Reels: state.Reels, user: state.user));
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

  Future _refreshLoadUserData(RefreshLoadUserData event, Emitter<ProfileState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    if (state.currentState == StateEnum.Success) {
      return;
    }
    // emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await UserApi().LoadUserData(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);
        if (event.currentUserId == user.id) {
          LocalStorageService().saveUserModel(user);
        }
        emit(state.copyWith(user: user, currentState: StateEnum.Success));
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

  Future _loadUserData(LoadUserData event, Emitter<ProfileState> emit) async {
    // emit(state.copyWith(currentState: StateEnum.loading));
    if (state.currentState == StateEnum.Success) {
      return;
    }
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await UserApi().LoadUserData(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);
        if (event.currentUserId == user.id) {
          LocalStorageService().saveUserModel(user);
        }
        emit(state.copyWith(user: user, currentState: StateEnum.Success));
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

  void _EmitList(EmitList event, Emitter<ProfileState> emit) {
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
    if (event.userId != event.currentUserId) {
      state.user!.following = event.isFollow;

      state.user!.followers_count = event.isFollow!
          ? state.user!.followers_count! + 1
          : state.user!.followers_count! - 1;
    }
    emit(state.copyWith(
        Reels: state.Reels, Posts: state.Posts, user: state.user));
  }

  FutureOr<void> _pinnPost(pinnPost event, Emitter<ProfileState> emit) {
    if (event.pinn) {
      LocalStorageService().pinned = event.PostId;
      MediaModel pinnedPost =
          state.Posts.firstWhere((e) => e.id == event.PostId);

      state.Posts.insert(0, pinnedPost);
      int oldPost = state.Posts.lastIndexWhere((e) => e.id == event.PostId);
      state.Posts.removeAt(oldPost);
    } else {
      LocalStorageService().pinned = null;
    }
    emit(state.copyWith(Posts: state.Posts));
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
