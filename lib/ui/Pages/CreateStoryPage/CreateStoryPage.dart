// ignore_for_file: must_be_immutable, unused_field

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/CreateStoryPage/bloc/create_story_bloc.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_bloc.dart';
import 'package:hashi/ui/Widgets/FeedPublic.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';
import 'package:video_player/video_player.dart';

class CreateStory extends StatefulWidget {
  FileArguments arguments;
  CreateStory({super.key, required this.arguments});

  @override
  State<CreateStory> createState() => _CreateStoryState();
}

late UserModel currentUser;

class _CreateStoryState extends State<CreateStory> {
  TextEditingController? Captioncontroller =
      new TextEditingController(text: '');
  VideoPlayerController? _controller;
  StateEnum _stateEnum = StateEnum.start;
  String path = "";
  bool isVideo = false;
  bool formatError = true;
  bool isArabic = LocalStorageService().language == 'ar';

  late final CreateStoryBloc _bloc;
  getFile() {
    path = widget.arguments.Info != null
        ? widget.arguments.Info!.path!
        : widget.arguments.pickedFile!.path;

    if (path.toLowerCase().endsWith("png") ||
        path.toLowerCase().endsWith("jpg") ||
        path.toLowerCase().endsWith("jpeg")) {
      formatError = false;
    } else if (path.toLowerCase().endsWith(".mp4") ||
        path.toLowerCase().endsWith(".3gp") ||
        path.toLowerCase().endsWith(".webm") ||
        path.toLowerCase().endsWith(".mkv") ||
        path.toLowerCase().endsWith(".flv") ||
        path.toLowerCase().endsWith(".vob") ||
        path.toLowerCase().endsWith(".ogv") ||
        path.toLowerCase().endsWith(".ogg") ||
        path.toLowerCase().endsWith(".drc") ||
        path.toLowerCase().endsWith(".gif") ||
        path.toLowerCase().endsWith(".gifv") ||
        path.toLowerCase().endsWith(".mng") ||
        path.toLowerCase().endsWith(".avi") ||
        path.toLowerCase().endsWith(".MTS") ||
        path.toLowerCase().endsWith(".M2TS") ||
        path.toLowerCase().endsWith(".TS") ||
        path.toLowerCase().endsWith(".mov") ||
        path.toLowerCase().endsWith(".qt") ||
        path.toLowerCase().endsWith(".wmv") ||
        path.toLowerCase().endsWith(".yuv") ||
        path.toLowerCase().endsWith(".rm") ||
        path.toLowerCase().endsWith(".rmvb") ||
        path.toLowerCase().endsWith(".viv") ||
        path.toLowerCase().endsWith(".asf") ||
        path.toLowerCase().endsWith(".amv") ||
        path.toLowerCase().endsWith(".m4p") ||
        path.toLowerCase().endsWith(".m4v") ||
        path.toLowerCase().endsWith(".mpg") ||
        path.toLowerCase().endsWith(".mp2") ||
        path.toLowerCase().endsWith(".mpeg") ||
        path.toLowerCase().endsWith(".mpe") ||
        path.toLowerCase().endsWith(".mpv") ||
        path.toLowerCase().endsWith(".mpg") ||
        path.toLowerCase().endsWith(".m2v") ||
        path.toLowerCase().endsWith(".m4v") ||
        path.toLowerCase().endsWith(".svi") ||
        path.toLowerCase().endsWith(".3g2") ||
        path.toLowerCase().endsWith(".mxf") ||
        path.toLowerCase().endsWith(".roq") ||
        path.toLowerCase().endsWith(".nsv") ||
        path.toLowerCase().endsWith(".flv") ||
        path.toLowerCase().endsWith(".f4v") ||
        path.toLowerCase().endsWith(".f4p") ||
        path.toLowerCase().endsWith(".f4a") ||
        path.toLowerCase().endsWith(".f4b")) {
      isVideo = true;
      _controller = VideoPlayerController.file(File(path));
      _controller!.addListener(() {
        setState(() {});
      });
      //_controller!.setLooping(true);
      _controller!.initialize().then((_) => setState(() {}));
      _controller!.play();
      formatError = false;
    } else {
      formatError = true;
    }
  }

/*
  showButtomSheet(context) {
    //Captioncontroller = new TextEditingController(text: '');
    showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      builder: (context) {
        return BlocProvider.value(
          value: _bloc,
          child: Container(
            clipBehavior: Clip.hardEdge,
            padding: EdgeInsets.only(
              right: 5,
              left: 5,
              bottom: MediaQuery.of(context).viewInsets.bottom,
            ),
            //height: 320,
            //width: mdw,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.horizontal(
                left: Radius.circular(10),
                right: Radius.circular(10),
              ),
              color: AppColors.whiteColor,
            ),
            child: ListView(
              shrinkWrap: true,
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.all(24),
              children: [
                ButomModelSheetHeader(
                    context, getLang(context, LangKey.WriteACaption)),
                SizedBox(
                  height: 24,
                ),
                Row(
                  children: [
                    Container(
                      clipBehavior: Clip.hardEdge,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(27.5)),
                      child: CircleAvatar(
                          backgroundColor: AppColors.lightGrey1,
                          radius: 27.5,
                          child: CachedNetworkImage(
                            imageUrl: currentUser.avatar!,
                          )
                          //Image.asset(Assets.company),
                          ),
                    ),
                    SizedBox(
                      width: 15,
                    ),
                    Text(
                      currentUser.name!,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                SizedBox(
                  height: 14,
                ),
                CustomTextFormField(
                  type: 1,
                  controller: Captioncontroller,
                  labelText: "",
                  maxLines: null,
                  textInputAction: TextInputAction.newline,
                  textInputType: TextInputType.multiline,
                  validatorFun: (p0) {
                    return null;
                  },
                ),
                SizedBox(
                  height: 14,
                ),
                BlocBuilder<CreateStoryBloc, CreateStoryState>(
                  builder: (context, state) {
                    return CustomeElevatedButton(
                      type: 3,
                      text: getLang(context, LangKey.Publish),
                      child: state.currentState == StateEnum.loading
                          ? SizedBox(
                              height: 25,
                              width: 25,
                              child: CircularProgressIndicator(
                                color: AppColors.whiteColor,
                                strokeWidth: 2,
                              ),
                            )
                          : null,
                      onPressedFun: () async {
                        if (state.currentState == StateEnum.loading) {
                          return;
                        }
                        String caption = Captioncontroller!.text;
                        Duration? duration = Duration(seconds: 6);
                        if (isVideo) {
                          duration = _controller!.value.duration;
                        }
                        if (widget.arguments.mediaType! ==
                            MediaTypes.story) //story
                        {
                          BlocProvider.of<CreateStoryBloc>(context).add(
                            CreateStoryE(context, widget.arguments.pickedFile!,
                                caption, widget.arguments.mediaType!, duration),
                          );
                        } else //reel
                        {
                          BlocProvider.of<CreateStoryBloc>(context).add(
                            CreateReelE(context, widget.arguments.pickedFile!,
                                caption, widget.arguments.mediaType!, duration),
                          );
                        }
                      },
                    );
                  },
                )
              ],
            ),
          ),
        );
      },
    );
  }
*/
  @override
  void initState() {
    getFile();
    Captioncontroller = new TextEditingController(text: '');
    currentUser = LocalStorageService().loadUserModel()!;
    _bloc = CreateStoryBloc();
    super.initState();
  }

  @override
  void dispose() {
    if (_controller != null) {
      _controller!.dispose();
    }
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var mdw = MediaQuery.of(context).size.width;
    var mdh = MediaQuery.of(context).size.height;
    return Scaffold(
      body: Column(
        children: [
          Container(
            height: mdh,
            child: Stack(
              fit: StackFit.expand,
              children: [
                formatError
                    ? Center(
                        child: Text(getLang(context, LangKey.FileFormatError)))
                    : !isVideo
                        ? ConstrainedBox(
                            constraints: new BoxConstraints(
                              maxHeight: mdh,
                            ),
                            child: Container(
                              color: AppColors.blackColor,
                              child: Image.file(
                                File(path),
                                fit: BoxFit.contain,
                                width: mdw,
                                //height:mdh,
                              ),
                            ),
                          )
                        : Container(
                            color: AppColors.blackColor,
                            child: AspectRatio(
                              aspectRatio: _controller!.value.aspectRatio,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: <Widget>[
                                  SizedBox.expand(
                                    child: FittedBox(
                                      fit: BoxFit.contain,
                                      child: SizedBox(
                                        width: _controller!.value.size.width,
                                        height: _controller!.value.size.height,
                                        child: VideoPlayer(_controller!),
                                      ),
                                    ),
                                  ),
                                  _ControlsOverlay(controller: _controller!),
                                  VideoProgressIndicator(
                                    _controller!,
                                    allowScrubbing: true,
                                    colors: VideoProgressColors(
                                        playedColor: AppColors.redColor,
                                        backgroundColor: AppColors.fontDark),
                                  ),
                                ],
                              ),
                            ),
                          ),
                //Spacer(),
                Positioned(
                  bottom: 24,
                  width: mdw,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CustomeElevatedButton(
                        type: 1,
                        text: getLang(context, LangKey.WriteACaption),
                        onPressedFun: () {
                          showButtomSheet(context);
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 24,
                ),
                Positioned(
                  left: !isArabic ? 10 : null,
                  top: 50,
                  right: !isArabic ? null : 10,
                  child: InkWell(
                    onTap: () {
                      Navigator.of(context).pop();
                    },
                    child: Icon(
                      Icons.arrow_back_ios_new_rounded,
                      size: 32,
                      color: AppColors.whiteColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  showButtomSheet(context) {
    //Captioncontroller = new TextEditingController(text: '');
    AddPostBloc bloc = new AddPostBloc();
    Duration? duration = Duration(seconds: 6);
    if (isVideo) {
      duration = _controller!.value.duration;
    }
    showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      builder: (context) {
        return CreateFeedContent(
          homeContext: context,
          currentUser: currentUser,
          isAdd: true,
          bloc: bloc,
          bloc2: _bloc,
          PostContentController: Captioncontroller!,
          type: widget.arguments.mediaType,
          pickedFile: widget.arguments.pickedFile,
          duration: duration,
        );
      },
    );
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({required this.controller});

  static const List<Duration> _exampleCaptionOffsets = <Duration>[
    Duration(seconds: -10),
    Duration(seconds: -3),
    Duration(seconds: -1, milliseconds: -500),
    Duration(milliseconds: -250),
    Duration.zero,
    Duration(milliseconds: 250),
    Duration(seconds: 1, milliseconds: 500),
    Duration(seconds: 3),
    Duration(seconds: 10),
  ];
  static const List<double> _examplePlaybackRates = <double>[
    0.25,
    0.5,
    1.0,
    1.5,
    2.0,
    3.0,
    5.0,
    10.0,
  ];

  final VideoPlayerController controller;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 50),
          reverseDuration: const Duration(milliseconds: 200),
          child: controller.value.isPlaying
              ? const SizedBox.shrink()
              : Container(
                  color: Colors.black26,
                  child: const Center(
                    child: Icon(
                      Icons.play_arrow,
                      color: AppColors.lightGrey,
                      size: 100.0,
                      semanticLabel: 'Play',
                    ),
                  ),
                ),
        ),
        GestureDetector(
          onTap: () {
            controller.value.isPlaying ? controller.pause() : controller.play();
          },
        ),
      ],
    );
  }
}
