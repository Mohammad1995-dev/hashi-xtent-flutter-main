import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/models/CreateStoryBody_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachmentModel.dart';
import 'package:hashi/main_sdk/apis/Story/services/StoryApis.dart';
import 'package:hashi/main_sdk/apis/TusClient/client.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/reel/services/reelApis.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/customAddingNotAllowed.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

import 'create_story_event.dart';
import 'create_story_state.dart';

class CreateStoryBloc extends Bloc<CreateStoryEvent, CreateStoryState> {
  CreateStoryBloc() : super(CreateStoryState()) {
    on<CreateStoryE>(_CreateStory);
    on<CreateReelE>(_CreateReel);
  }
  FutureOr<void> _CreateStory(
      CreateStoryE event, Emitter<CreateStoryState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _responseCheck =
        await StoryApi().CheckAddingStory();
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
    Tus tus = Tus();
    try {
      await tus.uploadFile(event.pickedFile);
    } on Exception {
      showErrorDialog(
          event.context,
          getLang(event.context, LangKey.SomethingWentWrong),
          ErrorsInvalidFieldsModel([]));

      emit(state.copyWith(currentState: StateEnum.start));
      return;
    }
    AttachmentModel att = tus.attachment!;
    List<AttachmentModel> atts = [];
    att.duration = event.duration!.inSeconds.toString();
    atts.add(att);
    CreateMediaBodyModel bodyModel = CreateMediaBodyModel(
        type: event.mediaType,
        attachments: atts,
        content: event.caption,
        mentions: event.Mentions,
        tags: event.Tags);
    ResponseState<MessageModel> _response =
        await StoryApi().CreateStory(bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        UserModel user = LocalStorageService().loadUserModel()!;
        user.story_count = user.story_count! + 1;
        LocalStorageService().saveUserModel(user);
        Fluttertoast.showToast(
            msg: getLang(event.context, LangKey.StoryAddedSuccessfully));
        Navigator.of(event.context).pushNamedAndRemoveUntil(
          Routes.mainPage,
          (route) => false,
        );
        /*
        List<NotificationModel> Notifications = [];
        for (var i = 0; i < _res.data.data['notifications'].length; i++) {
          print(_res.data.data['notifications'][i]);
          Notifications.add(NotificationModel.fromJson(
              _res.data.data['notifications'][i]['data']));
        }*/
        emit(state.copyWith(currentState: StateEnum.Success));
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

  FutureOr<void> _CreateReel(
      CreateReelE event, Emitter<CreateStoryState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _responseCheck =
        await ReelApi().CheckAddingReel();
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
    Tus tus = Tus();
    try {
      await tus.uploadFile(event.pickedFile);
    } on Exception {
      showErrorDialog(
          event.context,
          getLang(event.context, LangKey.SomethingWentWrong),
          ErrorsInvalidFieldsModel([]));

      emit(state.copyWith(currentState: StateEnum.start));
      return;
    }
    AttachmentModel att = tus.attachment!;
    List<AttachmentModel> atts = [];
    att.duration = event.duration!.inSeconds.toString();
    atts.add(att);
    CreateMediaBodyModel bodyModel = CreateMediaBodyModel(
        type: event.mediaType,
        attachments: atts,
        content: event.caption,
        mentions: event.Mentions,
        tags: event.Tags);
    ResponseState<MessageModel> _response =
        await ReelApi().CreateReel(bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        Fluttertoast.showToast(
            msg: getLang(event.context, LangKey.ReelAddedSuccessfully));
        Navigator.of(event.context).pushNamedAndRemoveUntil(
          Routes.mainPage,
          (route) => false,
        );
        emit(state.copyWith(currentState: StateEnum.Success));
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
}
