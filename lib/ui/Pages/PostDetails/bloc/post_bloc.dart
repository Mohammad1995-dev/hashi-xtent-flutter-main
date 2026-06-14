import 'dart:async';
import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/Comment/models/CommentModel.dart';
import 'package:hashi/main_sdk/apis/Comment/services/CommentApis.dart';
import 'package:hashi/main_sdk/apis/Post/model/UpdatePostBody_model.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/PostDetails/bloc/post_event.dart';
import 'package:hashi/ui/Pages/PostDetails/bloc/post_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:path_provider/path_provider.dart';

class PostBloc extends Bloc<PostEvent, PostState> {
  List<CommentModel> PostComments = [];
  PostBloc() : super(PostState()) {
    on<Emit>(_emitEvent);
    on<SetAtSignUsersList>(_setAtSignListEvent);
    on<SetCurrentKey>(_setCurrentKeyEvent);
    on<FillFilteredUsersList>(_fillFilteredUsersListEvent);
    //on<getPosts>(_getPosts);
    on<getPostDetails>(_getPostDetails);
    //on<setPostViewed>(_setPostViewed);
    //on<getPostViews>(_getPostViews);
    on<removePost>(_removePost);
    on<likePost>(_likePost);
    on<unlikePost>(_unlikePost);
    on<UpdatePostEvent>(_UpdatePost);
    on<getPostLikes>(_getPostLikes);
    on<createComment>(_createComment);
    on<updateComment>(_updateComment);
    on<getPostComments>(_getPostComments);
    on<likeComment>(_likeComment);
    on<unlikeComment>(_unlikeComment);
    on<removeComment>(_removeComment);
  }
  void _emitEvent(Emit event, Emitter<PostState> emit) async {
    emit(state.copyWith(
      AtSignUsersListHeight: state.AtSignUsersListHeight,
      AtSignUsersListTopPostion: state.AtSignUsersListTopPostion,
      FilteredUsersList: state.FilteredUsersList,
      currentKey: state.currentKey,
    ));
  }

  void _setAtSignListEvent(
      SetAtSignUsersList event, Emitter<PostState> emit) async {
    print("AtSignUsersListHeight is ${event.AtSignUsersListHeight}");
    emit(state.copyWith(
      AtSignUsersListHeight: event.AtSignUsersListHeight,
      AtSignUsersListTopPostion: event.AtSignUsersListTopPostion,
    ));
  }

  void _setCurrentKeyEvent(SetCurrentKey event, Emitter<PostState> emit) async {
    print("currentKey is ${event.currentKey}");
    emit(state.copyWith(
      currentKey: event.currentKey,
    ));
  }

  void _fillFilteredUsersListEvent(
      FillFilteredUsersList event, Emitter<PostState> emit) async {
    print("FilteredUsersList is ${event.FilteredUsersList}");
    emit(state.copyWith(
      FilteredUsersList: event.FilteredUsersList,
    ));
  }

/*
  Future _getPosts(getPosts event, Emitter<PostState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await PostApi().getPosts(event.userId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<MediaModel> Posts = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          Posts.add(MediaModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel PostsPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        if (Posts.length == 0) {
          Navigator.of(event.context).pop();
        } else {
          emit(state.copyWith(
            posts: Posts,
            postsPagination: PostsPagination,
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
*/
  Future _getPostDetails(getPostDetails event, Emitter<PostState> emit) async {
    if (state.currentState == StateEnum.Success) {
      return;
    }
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await PostApi().getPostDetails(event.postId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        MediaModel PostDetails = MediaModel.fromJson(_res.data.data['post']);
        if (PostDetails.attachments != null &&
            PostDetails.attachments!.length > 0) {
          for (var j = 0; j < PostDetails.attachments!.length; j++) {
            if (PostDetails.attachments![j].type == "VIDEO") {
              PostDetails.attachments![j].width = 225;
              PostDetails.attachments![j].height = 310;
              /*media.attachments![j].preview = getNewPreview(
                    media.attachments![j].preview!,
                    double.parse(media.attachments![j].width.toString()),
                    double.parse(media.attachments![j].height.toString()));
                await getImage(url: media.attachments![j].preview!);*/
            }
            double mdw = MediaQuery.of(event.context).size.width;
            PostDetails.attachments![j].height =
                (double.parse(PostDetails.attachments![j].height.toString()) *
                        (mdw - 28)) /
                    double.parse(PostDetails.attachments![j].width.toString());
          }
        }
        emit(state.copyWith(
          postDetails: PostDetails,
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

  Future _removePost(removePost event, Emitter<PostState> emit) async {
    ResponseState<MessageModel> _response =
        await PostApi().DeletePost(event.postId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        Navigator.of(event.context).pop();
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

  FutureOr<void> _UpdatePost(
      UpdatePostEvent event, Emitter<PostState> emit) async {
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
        state.postDetails = post;
        emit(state.copyWith(postDetails: state.postDetails));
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

  Future _likePost(likePost event, Emitter<PostState> emit) async {
    state.postDetails!.liked = true;
    emit(state.copyWith(postDetails: state.postDetails));
    ResponseState<MessageModel> _response =
        await PostApi().LikePost(event.postId);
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

        state.postDetails = post;

        emit(state.copyWith(postDetails: state.postDetails));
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

  Future _unlikePost(unlikePost event, Emitter<PostState> emit) async {
    state.postDetails!.liked = false;
    emit(state.copyWith(postDetails: state.postDetails));
    ResponseState<MessageModel> _response =
        await PostApi().UnlikePost(event.postId);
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

        state.postDetails = post;

        emit(state.copyWith(postDetails: state.postDetails));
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

  Future _getPostLikes(getPostLikes event, Emitter<PostState> emit) async {
    emit(state.copyWith(
      postLikesLoading: true,
    ));
    ResponseState<MessageModel> _response =
        await PostApi().getPostLikes(event.postId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> PostLikes = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          PostLikes.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel PostLikesPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          postLikes: PostLikes,
          postLikesPagination: PostLikesPagination,
          postLikesLoading: false,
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

  Future _getPostComments(
      getPostComments event, Emitter<PostState> emit) async {
    // if (state.postCommentsLoading == StateEnum.Success) {
    //   return;
    // }
    emit(state.copyWith(
      postCommentsLoading: StateEnum.loading,
    ));
    ResponseState<MessageModel> _response =
        await CommentApi().getComments(event.postId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {

        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          PostComments.add(CommentModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel PostCommentsPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          postComments: PostComments,
          postCommentsPagination: PostCommentsPagination,
          postCommentsLoading: StateEnum.Success,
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

  Future _createComment(createComment event, Emitter<PostState> emit) async {
    ResponseState<MessageModel> _response =
        await CommentApi().CreateComment(event.postId, event.comment);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        CommentModel comment = CommentModel.fromJson(_res.data.data["comment"]);
        state.postComments!.add(comment);
        state.postDetails!.comments_count =
            state.postDetails!.comments_count! + 1;
        emit(state.copyWith(postComments: state.postComments));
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

  Future _updateComment(updateComment event, Emitter<PostState> emit) async {
    ResponseState<MessageModel> _response =
        await CommentApi().UpdateComment(event.commentId, event.comment);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .comment = event.comment;
        emit(state.copyWith(postComments: state.postComments));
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

  Future _likeComment(likeComment event, Emitter<PostState> emit) async {
    state.postComments!
        .where((element) => element.id == event.commentId)
        .first
        .liked = true;
    state.postComments!
        .where((element) => element.id == event.commentId)
        .first
        .likes_count = state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count! +
        1;
    emit(state.copyWith(postComments: state.postComments));
    ResponseState<MessageModel> _response =
        await CommentApi().LikeComment(event.commentId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .liked = true;
        state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count = state.postComments!
                .where((element) => element.id == event.commentId)
                .first
                .likes_count! +
            1;
        emit(state.copyWith(postComments: state.postComments));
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

  Future _unlikeComment(unlikeComment event, Emitter<PostState> emit) async {
    state.postComments!
        .where((element) => element.id == event.commentId)
        .first
        .liked = false;
    state.postComments!
        .where((element) => element.id == event.commentId)
        .first
        .likes_count = state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count! -
        1;
    emit(state.copyWith(postComments: state.postComments));
    ResponseState<MessageModel> _response =
        await CommentApi().UnlikeComment(event.commentId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .liked = false;
        state.postComments!
            .where((element) => element.id == event.commentId)
            .first
            .likes_count = state.postComments!
                .where((element) => element.id == event.commentId)
                .first
                .likes_count! -
            1;
        emit(state.copyWith(postComments: state.postComments));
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

  Future _removeComment(removeComment event, Emitter<PostState> emit) async {
    ResponseState<MessageModel> _response =
        await CommentApi().RemoveComment(event.commentId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.postComments!
            .removeWhere((element) => element.id == event.commentId);
        state.postDetails!.comments_count =
            state.postDetails!.comments_count! - 1;
        emit(state.copyWith(postComments: state.postComments));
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
}
