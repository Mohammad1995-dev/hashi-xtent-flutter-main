import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Story/models/CreateStoryBody_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachmentModel.dart';
import 'package:hashi/main_sdk/apis/TusClient/client.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/service/UserApi.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/customAddingNotAllowed.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

import 'add_post_event.dart';
import 'add_post_state.dart';

class AddPostBloc extends Bloc<AddPostEvent, AddPostState> {
  AddPostBloc() : super(AddPostState()) {
    on<AddPostE>(_AddPost);
    on<LoadUserData>(_loadUserData);
    //on<UpdatePostEvent>(_UpdatePost);
    on<GetMentionsList>(_getMentionsList);
    on<Emit1>(_Emit);
  }
  FutureOr<void> _Emit(Emit1 event, Emitter<AddPostState> emit) async {
    state.currentState = StateEnum.loading;
    emit(state);
  }

  FutureOr<void> _AddPost(AddPostE event, Emitter<AddPostState> emit) async {
    state.currentState = StateEnum.loading;
    emit(state);
    ResponseState<MessageModel> _responseCheck =
        await PostApi().CheckAddingPost();
    if (_responseCheck is SuccessState) {
      SuccessState<MessageModel> _resCheck =
          _responseCheck as SuccessState<MessageModel>;
      if (!_resCheck.data.status) {
        if (_resCheck.data.code == '433') {
          emit(state.copyWith(
              errorMessage: _resCheck.data.message,
              currentState: StateEnum.start));
          Navigator.pop(event.context);
          await CustomNotAllowed(
              event.context, _resCheck.data.message, _resCheck.data.title);
          return;
        }
      }
    } else if (_responseCheck is ErrorState) {
      ErrorState<MessageModel> _res =
          _responseCheck as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
      return;
    }
    List<AttachmentModel> atts = [];

    if (event.pickedFiles != null && event.pickedFiles!.length > 0) {
      for (var i = 0; i < event.pickedFiles!.length; i++) {
        Tus tus = Tus();
        try {
          await tus.uploadFile(event.pickedFiles![i]);
        } on Exception catch (e) {
          showErrorDialog(
              event.context,
              getLang(event.context, LangKey.SomethingWentWrong),
              ErrorsInvalidFieldsModel([]));

          emit(state.copyWith(currentState: StateEnum.start));
          return;
        }
        tus.attachment!.duration = '6';
        atts.add(tus.attachment!);
      }
    }
    CreateMediaBodyModel bodyModel = CreateMediaBodyModel(
        type: event.mediaType,
        attachments: atts,
        content: event.caption,
        mentions: event.Mentions,
        tags: event.Tags);
    ResponseState<MessageModel> _response =
        await PostApi().CreatePost(bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        //state.PostContentController!.text = '';
        //state.imageList = [];
        emit(state);
        Fluttertoast.showToast(
            msg: getLang(event.context, LangKey.PostAddedSuccessfully));

        emit(state.copyWith(currentState: StateEnum.Success));
        Navigator.of(event.context).pushNamedAndRemoveUntil(
          Routes.mainPage,
          (route) => false,
        );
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

  Future _loadUserData(LoadUserData event, Emitter<AddPostState> emit) async {
    emit(state.copyWith(UserState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await UserApi().LoadUserData(event.userId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */

        UserModel user = UserModel.fromJson(_res.data.data['user']);
        await LocalStorageService().saveUserModel(user);

        emit(state.copyWith(user: user, UserState: StateEnum.Success));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, UserState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

/*
  Future<void> _UpdatePost(
      UpdatePostEvent event, Emitter<AddPostState> emit) async {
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
*/
  Future _getMentionsList(
      GetMentionsList event, Emitter<AddPostState> emit) async {
    List<UserModel> MentionsList = [];
    if (event.page > 1) {
      MentionsList = state.mentionsList;
    } else {
      state.mentionsList = [];
    }
    emit(state.copyWith(mentionsListLoading: true));
    ResponseState<MessageModel> _response =
        await PostApi().getMentionsList(event.page, event.search);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          MentionsList.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel MentionsListPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          mentionsList: MentionsList,
          mentionsListPagination: MentionsListPagination,
          mentionsListLoading: false,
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
}
