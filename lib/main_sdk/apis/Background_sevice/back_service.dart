import 'dart:async';
import 'dart:convert';
import 'dart:isolate';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_foreground_task/flutter_foreground_task.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/CreateStoryBody_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachmentModel.dart';
import 'package:hashi/main_sdk/apis/Story/services/StoryApis.dart';
import 'package:hashi/main_sdk/apis/TusClient/client.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/reel/services/reelApis.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:image_picker/image_picker.dart';
import 'package:workmanager/workmanager.dart';

@pragma('vm:entry-point')
void startCallback() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  await LocalStorageService.getInstance();

  // The setTaskHandler function must be called to handle the task in the background.
  FlutterForegroundTask.setTaskHandler(MyTaskHandler());
}

void initForegroundTask() {
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      id: 500,
      channelId: 'foreground_service',
      channelName: 'Foreground Service Notification',
      channelDescription:
          'This notification appears when the foreground service is running.',
      channelImportance: NotificationChannelImportance.HIGH,
      priority: NotificationPriority.HIGH,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: true,
      playSound: false,
    ),
    foregroundTaskOptions: const ForegroundTaskOptions(
      interval: 5000,
      isOnceEvent: false,
      autoRunOnBoot: true,
      allowWakeLock: true,
      allowWifiLock: true,
    ),
  );
}

Future<bool> startForegroundTask(
    ReceivePort? _receivePort,
    String caption,
    String mediaType,
    String pickedFiles,
    String mentions,
    String tags,
    String duration) async {
  // You can save data using the saveData function.
  await FlutterForegroundTask.saveData(key: 'caption', value: caption);
  await FlutterForegroundTask.saveData(key: 'mediaType', value: mediaType);
  await FlutterForegroundTask.saveData(key: 'pickedFiles', value: pickedFiles);
  await FlutterForegroundTask.saveData(key: 'mentions', value: mentions);
  await FlutterForegroundTask.saveData(key: 'tags', value: tags);
  await FlutterForegroundTask.saveData(key: 'duration', value: duration);
  // Register the receivePort before starting the service.
  final ReceivePort? receivePort = FlutterForegroundTask.receivePort;
  final bool isRegistered = _registerReceivePort(receivePort, _receivePort);
  if (!isRegistered) {
    print('Failed to register receivePort!');
    return false;
  }

  if (await FlutterForegroundTask.isRunningService) {
    return FlutterForegroundTask.restartService();
  } else {
    return FlutterForegroundTask.startService(
      notificationTitle: mediaType == MediaTypes.post
          ? 'Creating Post'
          : mediaType == MediaTypes.reel
              ? 'Creating Reel'
              : 'Creating Story',
      notificationText: 'Uploading Data Now ...',
      callback: startCallback,
    );
  }
}

bool _registerReceivePort(
    ReceivePort? newReceivePort, ReceivePort? _receivePort) {
  if (newReceivePort == null) {
    return false;
  }

  _closeReceivePort(_receivePort);

  _receivePort = newReceivePort;
  /*
    _receivePort?.listen((data) {
      if (data is int) {
        print('eventCount: $data');
      } else if (data is String) {
        if (data == 'onNotificationPressed') {
          Navigator.of(context).pushNamed('/resume-route');
        }
      } else if (data is DateTime) {
        print('timestamp: ${data.toString()}');
      }
    });
*/
  return _receivePort != null;
}

void _closeReceivePort(ReceivePort? _receivePort) {
  _receivePort?.close();
  _receivePort = null;
}

class MyTaskHandler extends TaskHandler {
  SendPort? _sendPort;

  // Called when the task is started.
  @override
  void onStart(DateTime timestamp, SendPort? sendPort) async {
    _sendPort = sendPort;

    // You can use the getData function to get the stored data.
    final mediaType =
        await FlutterForegroundTask.getData<String>(key: 'mediaType');
    final caption = await FlutterForegroundTask.getData<String>(key: 'caption');
    final CompinedTags =
        await FlutterForegroundTask.getData<String>(key: 'tags');
    final CompinedMentions =
        await FlutterForegroundTask.getData<String>(key: 'mentions');
    final CompinedFiles =
        await FlutterForegroundTask.getData<String>(key: 'pickedFiles');
    final inSeconds;
    if (mediaType! != MediaTypes.post) {
      inSeconds = await FlutterForegroundTask.getData<String>(key: 'duration');
    } else
      inSeconds = '';
    List<XFile> pickedFiles = [];
    if (CompinedFiles != null && CompinedFiles != '') {
      for (var i = 0; i < CompinedFiles.split('**,**').length; i++) {
        XFile file = XFile(CompinedFiles.split('**,**')[i]);
        pickedFiles.add(file);
      }
    }
    List<TagModel> Tags = [];
    if (CompinedTags != null && CompinedTags != '') {
      for (var i = 0; i < CompinedTags.split(',').length; i++) {
        TagModel tag =
            TagModel.fromJson(jsonDecode(CompinedTags.split(',')[i]));
        Tags.add(tag);
      }
    }
    List<MentionModel> Mentions = [];
    if (CompinedMentions != null && CompinedMentions != '') {
      for (var i = 0; i < CompinedMentions.split(',').length; i++) {
        MentionModel mention =
            MentionModel.fromJson(jsonDecode(CompinedMentions.split(',')[i]));
        Mentions.add(mention);
      }
    }
    if (mediaType == MediaTypes.post)
      await _AddPost(pickedFiles, Mentions, Tags, caption!);
    else if (mediaType == MediaTypes.reel)
      await _CreateReel(pickedFiles.first, Mentions, Tags, caption!, inSeconds);
    else
      await _CreateStory(
          pickedFiles.first, Mentions, Tags, caption!, inSeconds);
  }

  // Called every [interval] milliseconds in [ForegroundTaskOptions].
  @override
  void onRepeatEvent(DateTime timestamp, SendPort? sendPort) async {
    /*FlutterForegroundTask.updateService(
      notificationTitle: 'MyTaskHandler',
      notificationText: 'eventCount: $_eventCount',
    );

    // Send data to the main isolate.
    sendPort?.send(_eventCount);

    _eventCount++;
    */
  }

  // Called when the notification button on the Android platform is pressed.
  @override
  void onDestroy(DateTime timestamp, SendPort? sendPort) async {
    print('onDestroy');
  }

  // Called when the notification button on the Android platform is pressed.
  @override
  void onNotificationButtonPressed(String id) {
    print('onNotificationButtonPressed >> $id');
  }

  // Called when the notification itself on the Android platform is pressed.
  //
  // "android.permission.SYSTEM_ALERT_WINDOW" permission must be granted for
  // this function to be called.
  @override
  void onNotificationPressed() {
    // Note that the app will only route to "/resume-route" when it is exited so
    // it will usually be necessary to send a message through the send port to
    // signal it to restore state when the app is already started.
    // FlutterForegroundTask.launchApp("/resume-route");
    // _sendPort?.send('onNotificationPressed');
  }
}

@pragma('vm:entry-point')
void callbackDispatcher() async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();

  await LocalStorageService.getInstance();
  Workmanager().executeTask((task, inputData) async {
    showPermanentNotification(inputData!['mediaType']);
    String mediaType = inputData['mediaType'];
    String caption = inputData['caption'];
    String CompinedTags = inputData['tags'];
    String CompinedMentions = inputData['mentions'];
    String CompinedFiles = inputData['pickedFiles'];
    String inSeconds = '';
    if (inputData.containsKey('duration')) {
      inSeconds = inputData['duration'];
    }
    List<XFile> pickedFiles = [];
    if (CompinedFiles != '') {
      for (var i = 0; i < CompinedFiles.split('**,**').length; i++) {
        XFile file = XFile(CompinedFiles.split('**,**')[i]);
        pickedFiles.add(file);
      }
    }
    List<TagModel> Tags = [];
    if (CompinedTags != '') {
      for (var i = 0; i < CompinedTags.split(',').length; i++) {
        TagModel tag =
            TagModel.fromJson(jsonDecode(CompinedTags.split(',')[i]));
        Tags.add(tag);
      }
    }
    List<MentionModel> Mentions = [];
    if (CompinedMentions != '') {
      for (var i = 0; i < CompinedMentions.split(',').length; i++) {
        MentionModel mention =
            MentionModel.fromJson(jsonDecode(CompinedMentions.split(',')[i]));
        Mentions.add(mention);
      }
    }
    if (mediaType == MediaTypes.post)
      await _AddPost(pickedFiles, Mentions, Tags, caption);
    else if (mediaType == MediaTypes.reel)
      await _CreateReel(pickedFiles.first, Mentions, Tags, caption, inSeconds);
    else
      await _CreateStory(pickedFiles.first, Mentions, Tags, caption, inSeconds);

    await deleteNotification(0);
    return Future.value(true);
  });
}

Future<void> showPermanentNotification(String type) async {
  const AndroidNotificationDetails androidPlatformChannelSpecifics =
      AndroidNotificationDetails(
    '0',
    'Your Channel Name',
    channelDescription: 'Your Channel Description',
    importance: Importance.max,
    priority: Priority.high,
    ongoing: true, // Set this to true for a permanent notification
  );
  const NotificationDetails platformChannelSpecifics = NotificationDetails(
      android: androidPlatformChannelSpecifics,
      iOS: DarwinNotificationDetails());

  await FlutterLocalNotificationsPlugin().show(
    0, // Notification ID
    type == MediaTypes.post
        ? 'Creating Post'
        : type == MediaTypes.reel
            ? 'Creating Reel'
            : 'Creating Story',
    'Uploading Data Now ...',
    platformChannelSpecifics,
  );
}

FutureOr<void> _AddPost(List<XFile> pickedFiles, List<MentionModel> mentions,
    List<TagModel> tags, String caption) async {
  ResponseState<MessageModel> _responseCheck =
      await PostApi().CheckAddingPost();
  if (_responseCheck is SuccessState) {
    SuccessState<MessageModel> _resCheck =
        _responseCheck as SuccessState<MessageModel>;
    if (!_resCheck.data.status) {
      if (_resCheck.data.code == '433') {
        /*await CustomNotAllowed(
              event.context, _resCheck.data.message, _resCheck.data.title);*/
        return;
      }
    }
  } else if (_responseCheck is ErrorState) {
    ErrorState<MessageModel> _res = _responseCheck as ErrorState<MessageModel>;
    return;
  }
  List<AttachmentModel> atts = [];

  if (pickedFiles.length > 0) {
    for (var i = 0; i < pickedFiles.length; i++) {
      Tus tus = Tus();
      try {
        await tus.uploadFile(pickedFiles[i]);
      } on Exception catch (e) {
        return;
      }
      tus.attachment!.duration = '6';
      atts.add(tus.attachment!);
    }
  }
  CreateMediaBodyModel bodyModel = CreateMediaBodyModel(
      type: MediaTypes.post,
      attachments: atts,
      content: caption,
      mentions: mentions,
      tags: tags);
  ResponseState<MessageModel> _response = await PostApi().CreatePost(bodyModel);
  if (_response is SuccessState) {
    SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
    if (_res.data.status) {
      //state.PostContentController!.text = '';
      //state.imageList = [];
      Fluttertoast.showToast(msg: 'Post Added Successfully');
    } else {
      Fluttertoast.showToast(msg: _res.data.message);
    }
  } else if (_response is ErrorState) {
    ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
    //showErrorDialog(event.context, _res.errorMessage.error!.message,
    //ErrorsInvalidFieldsModel([]));
  }
}

FutureOr<void> _CreateStory(XFile pickedFile, List<MentionModel> mentions,
    List<TagModel> tags, String caption, String inSeconds) async {
  ResponseState<MessageModel> _responseCheck =
      await StoryApi().CheckAddingStory();
  if (_responseCheck is SuccessState) {
    SuccessState<MessageModel> _resCheck =
        _responseCheck as SuccessState<MessageModel>;
    if (!_resCheck.data.status) {
      if (_resCheck.data.code == '433') {
        /*
          await CustomNotAllowed(
              event.context, _resCheck.data.message, _resCheck.data.title);
              */
        return;
      }
    }
  } else if (_responseCheck is ErrorState) {
    ErrorState<MessageModel> _res = _responseCheck as ErrorState<MessageModel>;
    /*showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));*/
    return;
  }
  Tus tus = Tus();
  try {
    await tus.uploadFile(pickedFile);
  } on Exception {
    /*  showErrorDialog(
          event.context,
          getLang(event.context, LangKey.SomethingWentWrong),
          ErrorsInvalidFieldsModel([]));
*/
    return;
  }
  AttachmentModel att = tus.attachment!;
  List<AttachmentModel> atts = [];
  att.duration = inSeconds;
  atts.add(att);
  CreateMediaBodyModel bodyModel = CreateMediaBodyModel(
      type: MediaTypes.story,
      attachments: atts,
      content: caption,
      mentions: mentions,
      tags: tags);
  ResponseState<MessageModel> _response =
      await StoryApi().CreateStory(bodyModel);
  if (_response is SuccessState) {
    SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
    if (_res.data.status) {
      UserModel user = LocalStorageService().loadUserModel()!;
      user.story_count = user.story_count! + 1;
      LocalStorageService().saveUserModel(user);
      Fluttertoast.showToast(msg: 'Story Added Successfully');
    } else {
      Fluttertoast.showToast(msg: _res.data.message);
    }
  } else if (_response is ErrorState) {
    ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
    /*
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
          */
  }
}

FutureOr<void> _CreateReel(XFile pickedFile, List<MentionModel> mentions,
    List<TagModel> tags, String caption, String inSeconds) async {
  ResponseState<MessageModel> _responseCheck =
      await ReelApi().CheckAddingReel();
  if (_responseCheck is SuccessState) {
    SuccessState<MessageModel> _resCheck =
        _responseCheck as SuccessState<MessageModel>;
    if (!_resCheck.data.status) {
      if (_resCheck.data.code == '433') {
        /*
          emit(state.copyWith(
              errorMessage: _resCheck.data.message,
              currentState: StateEnum.start));

          Navigator.pop(event.context);
          await CustomNotAllowed(
              event.context, _resCheck.data.message, _resCheck.data.title);
              */
        return;
      }
    }
  } else if (_responseCheck is ErrorState) {
    ErrorState<MessageModel> _res = _responseCheck as ErrorState<MessageModel>;
    /*showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
          */
    return;
  }
  Tus tus = Tus();
  try {
    await tus.uploadFile(pickedFile);
  } on Exception {
    /*showErrorDialog(
          event.context,
          getLang(event.context, LangKey.SomethingWentWrong),
          ErrorsInvalidFieldsModel([]));*/
    return;
  }
  AttachmentModel att = tus.attachment!;
  List<AttachmentModel> atts = [];
  att.duration = inSeconds;
  atts.add(att);
  CreateMediaBodyModel bodyModel = CreateMediaBodyModel(
      type: MediaTypes.reel,
      attachments: atts,
      content: caption,
      mentions: mentions,
      tags: tags);
  ResponseState<MessageModel> _response = await ReelApi().CreateReel(bodyModel);
  if (_response is SuccessState) {
    SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
    if (_res.data.status) {
      Fluttertoast.showToast(msg: 'Reel Added Successfully');
    } else {
      Fluttertoast.showToast(msg: _res.data.message);
    }
  } else if (_response is ErrorState) {
    ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
    /*showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));*/
  }
}

Future<void> deleteNotification(int notificationId) async {
  await FlutterLocalNotificationsPlugin().cancel(notificationId);
}
