import 'dart:async';
import 'dart:math';


import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/Share.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_bloc.dart';
import 'package:hashi/ui/Pages/ReelDetails/bloc/reel_bloc.dart';
import 'package:hashi/ui/Widgets/FeedPublic.dart';
import 'package:hashi/ui/Widgets/InteractiveList/InteractiveList.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/OptionsPublic.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/custon_dialog_box.dart';
import 'package:hashi/ui/Widgets/reel/video_item_config.dart';

import 'package:hashi/constants/duration.dart';
import 'package:hashtagable/hashtagable.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

import '../../Widgets/customStory.dart';
import '../../Widgets/user_type_container/user_type_widget.dart';
import 'bloc/reel_event.dart';
import 'bloc/reel_state.dart';

class VideoItemWidget extends StatefulWidget {
  final int pageIndex;
  final int currentPageIndex;
  final bool isPaused;
  final Function(bool isInitialized) onVideoInitialized;
  /// Video ended callback
  ///
  final void Function()? videoEnded;

  final VideoItemConfig config;

  /// Video Information: like count, like, more, name song, ....
  ///
  final MediaModel reelInfo;
  final UserModel currentUser;
  final BuildContext parentContext;
  final ReelBloc bloc;
  final ReelState state;
//  /// Video network url
//  ///
//  final String url;

  /// Video Info Customizable
  ///
  final Widget? customVideoInfoWidget;

  const VideoItemWidget(
      {
      /// video information
      required this.reelInfo,
      required this.onVideoInitialized, // Pass callback in constructor
      required this.currentUser,
      required this.parentContext,
      required this.bloc,
      required this.state,

      /// video config
      this.config = const VideoItemConfig(
          loop: true,
          itemLoadingWidget: CircularProgressIndicator(),
          autoPlayNextVideo: true),
      required this.pageIndex,
      required this.currentPageIndex,
      required this.isPaused,
      this.customVideoInfoWidget,
      this.videoEnded});

  @override
  State<StatefulWidget> createState() => _VideoItemWidgetState();
}

class _VideoItemWidgetState extends State<VideoItemWidget> {
  late VideoPlayerController? _videoPlayerController;
  bool initialized = false;
  bool actualDisposed = false;
  bool isEnded = false;
  bool isArabic = LocalStorageService().language == 'ar';
  String firstHalf = "";
  String secondHalf = "";
  bool flag = true;
  bool isStart = true;
  bool isStart2 = true;
  late ReelBloc _bloc;
  late Timer _timer;
  int _page = 1;
  bool postCommentsTimer = true; // تأكد من تغيير هذه القيمة وفقًا لاحتياجاتك
  int secondsNew = 1000;
  ///
  ///
  @override
  void initState() {
    super.initState();
    _bloc = ReelBloc();
    _timer = Timer.periodic(Duration(milliseconds: secondsNew), (Timer t) {
      if (postCommentsTimer&&_page<=10) {
        _bloc.add(getReelComments(context, widget.reelInfo.id!, _page));
        _page++;
      }
    });
    _initVideoController();
  }

  ///
  ///
  @override
  Widget build(BuildContext context) {
    // context = widget.parentContext;
    bool isLandscape = false;

    // salek fix background voice issue
    if (initialized && _videoPlayerController != null && _videoPlayerController!.value.isInitialized) {
      isLandscape = _videoPlayerController!.value.size.width >
          _videoPlayerController!.value.size.height;
    }
    if (isStart) {
      _pauseAndPlayVideo();
      isStart = false;
    }

    return Center(
      child: Stack(
        children: [
          _renderPortraitVideo(),
          _renderVideoInfo(),
        ],
      ),
    );
  }

  ///
  ///
  @override
  void dispose() {
    _timer.cancel();
    if (initialized && _videoPlayerController != null) {
      _videoPlayerController!.removeListener(_videoListener);
      _videoPlayerController!.dispose();
      _videoPlayerController = null;
    }
    widget.onVideoInitialized(false);
    actualDisposed = true;
    super.dispose();
  }

  void stopAndDisposeVideo() {
    if (_videoPlayerController!.value.isPlaying) {
      _videoPlayerController!.removeListener(_videoListener);
      _videoPlayerController!.pause(); // إيقاف التشغيل
      // _videoPlayerController!.dispose(); // تحرير الموارد
      // _videoPlayerController = null; // تعيينه إلى null
    }

  }

  /// Video initialization
  ///
  void _initVideoController() {
    if (widget.reelInfo.attachments![0].asset == null) return;
    // Init video from network url

    Uri uri = Uri.parse(widget.reelInfo.attachments![0].asset!);
    String auth = uri.authority;
    var unencodedPath = uri.path;

    _videoPlayerController =
        VideoPlayerController.networkUrl(Uri.https(auth, unencodedPath));

    _videoPlayerController!.addListener(_videoListener);
    _videoPlayerController!.initialize().then((_) {
      setState(() {
        _videoPlayerController!.setLooping(widget.config.loop);
        initialized = true;
        widget.onVideoInitialized(true);
        // Check if the video is not playing and there is audio, then play it
        if (!_videoPlayerController!.value.isPlaying && _videoPlayerController!.value.volume > 0) {
          _videoPlayerController!.play();
        }

      });
    });
  }

  /// Video controller listener
  ///
  void _videoListener() {
    if (!initialized) return;

    if (_videoPlayerController?.value.position != null &&
        _videoPlayerController?.value.duration != null) {
      /// check if video has ended
      ///
      if (_videoPlayerController!.value.position >=
          _videoPlayerController!.value.duration) {
        if (widget.config.autoPlayNextVideo &&
            widget.videoEnded != null &&
            !isEnded) {
          isEnded = true;
          widget.videoEnded!();
        }
      }
    }
  }

  void _pauseAndPlayVideo() {
    if (initialized && _videoPlayerController != null) {
      if (widget.pageIndex == widget.currentPageIndex &&
          !widget.isPaused &&
          initialized) {
        _videoPlayerController?.play().then((value) {});
      } else {
        _videoPlayerController?.pause().then((value) {});
      }
    }
  }

  Widget _renderPortraitVideo() {
    // if (!initialized) {
    //   widget.bloc.add(setReelViewed(widget.reelInfo.id!));
    //   return Column(
    //     children: [
    //       Expanded(
    //         child: CachedNetworkImage(
    //           imageUrl: widget.reelInfo.attachments![0].preview!,
    //           errorWidget: (context, url, error) {
    //             return Center(
    //                 child: CircularProgressIndicator(
    //               color: AppColors.font,
    //             ));
    //           },
    //           fit: BoxFit.cover,
    //           alignment: Alignment.center,
    //         ),
    //       ),
    //     ],
    //   );
    // }
    if (!initialized) {
      widget.bloc.add(setReelViewed(widget.reelInfo.id!));
      return Center(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // salek cancel added
            CircularProgressIndicator(color: AppColors.font), // Loading spinner
            Positioned(
              child: IconButton(
                icon: Icon(Icons.cancel, color: AppColors.whiteColor),
                onPressed: (){
                  _videoPlayerController?.dispose();
                  Navigator.of(context).pop();
                },
              ),
            ),
          ],
        ),
      );
    }
    if (_videoPlayerController == null)
      return Center(
        child: CircularProgressIndicator(
          color: AppColors.font,
        ),
      );

    var tmp = MediaQuery.of(context).size;

    var screenH = max(tmp.height, tmp.width);
    var screenW = min(tmp.height, tmp.width);
    tmp = _videoPlayerController!.value.size;
    List<String> content = ContentProccess(widget.reelInfo.content ?? '');
    firstHalf = content[0];
    secondHalf = content[1];

    return Center(
      child: OverflowBox(
        child: VisibilityDetector(
          onVisibilityChanged: _handleVisibilityDetector,
          key: Key('key_${widget.currentPageIndex}'),
          child: Column(
            children: [
              Container(
                color: Colors.black,
                height: screenH,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    1 == 2
                        ? Center(
                            child: Text(
                              getLang(context, LangKey.FileFormatError),
                            ),
                          )
                        : Container(
                            color: AppColors.blackColor,
                            child: AspectRatio(
                              aspectRatio:
                                  _videoPlayerController!.value.aspectRatio,
                              child: Stack(
                                alignment: Alignment.bottomCenter,
                                children: <Widget>[
                                  Container(
                                    height:  double.infinity,
                                    width:  double.infinity,
                                        // width: _videoPlayerController!
                                        //     .value.size.width,
                                        // height: _videoPlayerController!
                                        //     .value.size.height,
                                        child: VideoPlayer(
                                            _videoPlayerController!),
                                      ),

                                  _ControlsOverlay(
                                      controller: _videoPlayerController!),
                                  VideoProgressIndicator(
                                    _videoPlayerController!,
                                    allowScrubbing: true,
                                    colors: VideoProgressColors(
                                        playedColor: AppColors.redColor,
                                        backgroundColor: AppColors.fontDark),
                                  ),
                                  Positioned(
                                    top: 50,
                                    left: 15,
                                    child: Row(
                                      children: [
                                        InkWell(
                                            onTap: () {
                                              Navigator.of(context).pop();
                                            },
                                            child: Padding(
                                              padding: const EdgeInsets.only(
                                                  right: 5),
                                              child: Icon(
                                                Icons
                                                    .arrow_back_ios_new_rounded,
                                                color: AppColors.whiteColor,
                                                size: 30,
                                              ),
                                            )),
                                        Visibility(
                                          visible: widget.currentUser.id ==
                                              widget.reelInfo.user?.id,
                                          child: InkWell(
                                            onTap: () {
                                              _videoPlayerController!.pause();
                                              InteractiveList(
                                                  context,
                                                  widget.currentUser,
                                                  widget.reelInfo,
                                                  MediaTypes.reel,
                                                  true);
                                            },
                                            child: Container(
                                              height: 30,
                                              width: 90,
                                              decoration: BoxDecoration(
                                                color: AppColors.lightGrey,
                                                borderRadius:
                                                    BorderRadius.circular(20),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  widget.reelInfo.views_count
                                                          .toString() +
                                                      ' ' +
                                                      getLang(context,
                                                          LangKey.Views),
                                                  style: TextStyle(
                                                      color:
                                                          AppColors.whiteColor,
                                                      fontSize: 12),
                                                ),
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 50,
                                    right: 15,
                                    child: InkWell(
                                      onTap: () async {
                                        if (_videoPlayerController!
                                            .value.isPlaying)
                                          _videoPlayerController!.pause();
                                        if (widget.currentUser.id ==
                                            widget.reelInfo.user?.id) {
                                          await optionsMyReel(
                                              context,
                                              widget.state,
                                              widget.pageIndex);
                                        } else {
                                          bool followDetect =
                                              widget.reelInfo.user?.following ?? false;

                                          await optionsPuplic(
                                              context,
                                              widget.currentUser,
                                              widget.reelInfo,
                                              MediaTypes.reel,false);
                                          if (followDetect !=
                                              widget
                                                  .reelInfo.user!.following!) {
                                            widget.bloc.add(EmitList(
                                                widget.reelInfo.user!.id,
                                                widget
                                                    .reelInfo.user!.following));
                                          }
                                        }
                                      },
                                      child: SvgIcon(
                                        SvgIcons.OptionsWhite,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 15,
                                    right: 15,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Column(
                                          children: [
                                            InkWell(
                                              onTap: () {
                                                if (widget.reelInfo.liked ??
                                                    false) {
                                                  widget.bloc.add(
                                                    unlikeReel(context,
                                                        widget.reelInfo.id!),
                                                  );
                                                } else {
                                                  widget.bloc.add(
                                                    likeReel(context,
                                                        widget.reelInfo.id!),
                                                  );
                                                }
                                              },
                                              child: SvgIcon(
                                                !widget.reelInfo.liked!
                                                    ? SvgIcons.likeWhite
                                                    : SvgIcons.liked,
                                                size: !widget.reelInfo.liked!
                                                    ? 34
                                                    : 34,
                                              ),
                                            ),
                                            SizedBox(
                                              height: 5,
                                            ),
                                            InkWell(
                                              onTap: () {
                                                InteractiveList(
                                                    context,
                                                    widget.currentUser,
                                                    widget.reelInfo,
                                                    MediaTypes.reel,
                                                    false);
                                              },
                                              child: Text(
                                                widget.reelInfo.likes_count
                                                    .toString(),
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    color: AppColors.whiteColor,
                                                    fontWeight:
                                                        FontWeight.w600),
                                              ),
                                            )
                                          ],
                                        ),
                                        SizedBox(
                                          height: 24,
                                        ),
                                        InkWell(
                                          onTap: () {
                                            optionsComments(
                                                widget.parentContext,
                                                widget.reelInfo);
                                          },
                                          child: Column(
                                            children: [
                                              SvgIcon(
                                                SvgIcons.comment,
                                                size: 34
                                              ),
                                              SizedBox(
                                                height: 5,
                                              ),
                                              Text(
                                                widget.reelInfo.comments_count
                                                    .toString(),
                                                style: TextStyle(
                                                    color: AppColors.whiteColor,
                                                    fontSize: 14,
                                                    fontWeight:
                                                        FontWeight.w600),
                                              )
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 24,
                                        ),
                                        InkWell(
                                          onTap: () async {
                                            await Shares().share(
                                                widget.reelInfo.share_url!);
                                          },
                                          child: SvgIcon(
                                            SvgIcons.shareWhite,
                                            size: 24,
                                          ),
                                        ),
                                        SizedBox(
                                          height: 24,
                                        ),
                                        SizedBox(
                                          width: screenW,
                                          child: Row(
                                            children: [
                                              InkWell(
                                                onTap: () {

                                                  stopAndDisposeVideo();
                                                  if ((widget.reelInfo.user?.story_count ?? 0) > 0)
                                                  Navigator.pushNamed(
                                                    context,
                                                    Routes.storyDetails,
                                                    arguments: FileArguments(
                                                      pickedFile: null,
                                                      Info: null,
                                                      userId: widget.reelInfo.user?.id, // 44,
                                                    ),
                                                  );
                                                },
                                                child: CustomStory(
                                                  removeAddIcon: true,
                                                  isPosts: true,
                                                  isProfile: true,
                                                  onTapIcon: () {
                                                  } ,
                                                  user: widget.reelInfo.user ?? UserModel(),
                                                ),
                                              ),
                                              SizedBox(
                                                width: 10,
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  InkWell(
                                                    onTap: () {
                                                      if (widget.reelInfo.user!.id == LocalStorageService().loadUserModel()?.id)
                                                        return;
                                                      // _videoPlayerController!
                                                      //     .pause();
                                                      // salek all added
                                                      stopAndDisposeVideo();

                                                      Navigator.pushNamed(
                                                        context,
                                                        Routes.profile,
                                                        arguments:
                                                            ProfileArguments(
                                                          userId: widget
                                                              .reelInfo
                                                              .user!
                                                              .id!,
                                                        ),
                                                      );
                                                    },
                                                    child: Row(
                                                      children: [
                                                        // salek
                                                        // if (widget.reelInfo
                                                        //         .user!.type ==
                                                        //     UserType.Business)
                                                        //   SvgIcon(
                                                        //     SvgIcons
                                                        //         .businessLogo,
                                                        //     size: 24,
                                                        //   ),
                                                        SizedBox(
                                                          width: 170,
                                                          child: Text(
                                                            widget.reelInfo
                                                                .user!.name!,
                                                            style: TextStyle(
                                                                fontSize: 16,
                                                                fontWeight:
                                                                    FontWeight
                                                                        .w700,
                                                                color: AppColors
                                                                    .whiteColor),
                                                            overflow:
                                                                TextOverflow
                                                                    .ellipsis,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (widget.reelInfo.user!.type == UserType.Business)
                                                    UserTypeContainer(isBusiness: true,)
                                                  else
                                                    UserTypeContainer(isBusiness: false,),
                                                  Padding(
                                                    padding:
                                                        const EdgeInsets.only(
                                                            left: 6),
                                                    child: Text(
                                                              widget.reelInfo
                                                                  .created_since ?? "",
                                                      style: TextStyle(
                                                          fontSize: 10,
                                                          color: AppColors
                                                              .whiteColor),
                                                    ),
                                                  )
                                                ],
                                              ),
                                              /*
                                                                    SizedBox(
                                                                      width: !isFollow
                                                                          ? mdw * 0.2
                                                                          : mdw * 0.2 - 20,
                                                                    ),*/
                                              Spacer(),
                                              if (widget.reelInfo.user?.id !=
                                                  widget.currentUser.id)
                                                InkWell(
                                                  onTap: () {
                                                    if (widget.reelInfo.user!
                                                        .following!) {
                                                      widget.bloc.add(UnFollow(
                                                          context,
                                                          widget.reelInfo.user?.id ?? 0));
                                                    } else
                                                      widget.bloc.add(Follow(
                                                          context,
                                                          widget.reelInfo.user?.id??0));
                                                  },
                                                  child: Container(
                                                    height: 35,
                                                    padding:
                                                        EdgeInsets.symmetric(
                                                            horizontal: 10),
                                                    decoration: BoxDecoration(
                                                      color: widget.reelInfo
                                                              .user!.following!
                                                          ? AppColors.whiteColor
                                                              .withOpacity(0.2)
                                                          : AppColors
                                                              .transparent,
                                                      border: Border.all(
                                                          color: AppColors
                                                              .whiteColor,
                                                          width: 1),
                                                      borderRadius:
                                                          BorderRadius.circular(
                                                              5),
                                                    ),
                                                    child: Center(
                                                      child: !widget.reelInfo
                                                              .user!.following!
                                                          ? Text(
                                                              '+  ' +
                                                                  getLang(
                                                                      context,
                                                                      LangKey
                                                                          .Follow),
                                                              style: TextStyle(
                                                                  fontSize: 12,
                                                                  color: AppColors
                                                                      .whiteColor,
                                                                  fontWeight:
                                                                      FontWeight
                                                                          .w600),
                                                            )
                                                          : Row(
                                                              children: [
                                                                SvgIcon(
                                                                  SvgIcons
                                                                      .FollowingWhite,
                                                                  size: 12,
                                                                ),
                                                                SizedBox(
                                                                  width: 5,
                                                                ),
                                                                Text(
                                                                  getLang(
                                                                      context,
                                                                      LangKey
                                                                          .Following),
                                                                  style: TextStyle(
                                                                      fontSize:
                                                                          12,
                                                                      color: AppColors
                                                                          .whiteColor,
                                                                      fontWeight:
                                                                          FontWeight
                                                                              .w600),
                                                                )
                                                              ],
                                                            ),
                                                    ),
                                                  ),
                                                )
                                            ],
                                          ),
                                        ),
                                        SizedBox(
                                          height: 10,
                                        ),
                                        InkWell(
                                          onLongPress: () {
                                            if (widget.reelInfo.content !=
                                                    null &&
                                                widget.reelInfo.content != '') {
                                              Clipboard.setData(ClipboardData(
                                                  text:
                                                      widget.reelInfo.content ??
                                                          ''));
                                              Fluttertoast.showToast(
                                                  msg: 'copied to Clipboard');
                                            }
                                          },
                                          child: Container(
                                            padding:
                                                EdgeInsets.only(bottom: 40),
                                            child: HashTagText(
                                              text: widget.reelInfo.content ==
                                                      null
                                                  ? ''
                                                  : flag
                                                      ? (firstHalf +
                                                          (secondHalf == ""
                                                              ? ""
                                                              : "..."))
                                                      : (firstHalf +
                                                          secondHalf),
                                              decorateAtSign: true,
                                              basicStyle: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.white),
                                              decoratedStyle: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.blue),
                                              textAlign: TextAlign.start,
                                              onTap: (text) {
                                                if (text.startsWith("@")) {
                                                  int id = int.parse(widget
                                                      .reelInfo.mentions!
                                                      .firstWhere((element) =>
                                                          element["source_text"]
                                                              .toString() ==
                                                          text
                                                              .replaceAll(
                                                                  '@', '')
                                                              .replaceAll('_',
                                                                  ' '))["id"]
                                                      .toString());
                                                  if (widget.reelInfo.user!.id == LocalStorageService().loadUserModel()?.id)
                                                    return;
                                                  stopAndDisposeVideo();

                                                  Navigator.pushNamed(
                                                    context,
                                                    Routes.profile,
                                                    arguments: ProfileArguments(
                                                      userId: id,
                                                    ),
                                                  );
                                                } else if (text
                                                    .startsWith("#")) {
                                                  print(text);
                                                  stopAndDisposeVideo();

                                                  Navigator.pushNamed(
                                                    context,
                                                    Routes.search,
                                                    arguments: SearchArguments(
                                                      keyword: text,
                                                    ),
                                                  );
                                                }
                                              },
                                            ),
                                          ),
                                        ),
                                        Visibility(
                                          visible: secondHalf != "",
                                          child: Padding(
                                            padding: const EdgeInsets.only(
                                                bottom: 8),
                                            child: InkWell(
                                              child: new Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment.end,
                                                children: <Widget>[
                                                  new Text(
                                                    flag
                                                        ? "read more"
                                                        : "read less",
                                                    style: new TextStyle(
                                                        color:
                                                            AppColors.darkGrey),
                                                  ),
                                                ],
                                              ),
                                              onTap: () {
                                                setState(() {
                                                  flag = !flag;
                                                });
                                              },
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  )
                                ],
                              ),
                            ),
                          ),
                    //Spacer(),

                    SizedBox(
                      height: 24,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderVideoInfo() {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;
    return Container(
      width: w,
      height: h,
      child: widget.customVideoInfoWidget != null
          ? widget.customVideoInfoWidget
          : Container(),
    );
  }

  void _handleVisibilityDetector(VisibilityInfo info) {
    if (info.visibleFraction == 0) {
      if (!actualDisposed &&
          widget.pageIndex == widget.currentPageIndex &&
          !widget.isPaused &&
          initialized) {
        if (_videoPlayerController != null) {
          _videoPlayerController?.pause().then((value) {});
        }
      }
    } else {
      _videoPlayerController?.play().then((value) {});
    }
  }

  Future<dynamic> optionsComments(BuildContext context, MediaModel Reel) {
    TextEditingController commentController = new TextEditingController();
    int editId = 0;

    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: AppColors.whiteColor,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      context: context,
      builder: (context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return Container(
              clipBehavior: Clip.hardEdge,
              padding: EdgeInsets.only(
                  top: 5,
                  left: 5,
                  right: 5,
                  bottom: MediaQuery.of(context1).viewInsets.bottom),
              //height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              // salek edited fix error
              child: SingleChildScrollView(
                child: Container(
                  padding: EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ButomModelSheetHeader(
                        context,
                        getLang(context, LangKey.Comments),
                      ),
                      SizedBox(
                        height: 24,
                      ),
                      BlocProvider.value(
                        value: _bloc,
                        child: BlocBuilder<ReelBloc, ReelState>(
                          builder: (context, state) {
                            if(state.ReelCommentsPagination?.next_page==null){
                              postCommentsTimer = false;
                            }
                            if (state.ReelCommentsState == StateEnum.loading)
                              return Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.font,
                                ),
                              );
                            else
                              return ListView.separated(
                                  shrinkWrap: true,
                                  physics: NeverScrollableScrollPhysics(),
                                  itemBuilder: (context, index) {
                                    return Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          clipBehavior: Clip.hardEdge,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(24)),
                                          child: CircleAvatar(
                                            radius: 24,
                                            child: CachedNetworkImage(
                                              imageUrl: state.ReelComments![index]
                                                  .user!.avatar!,
                                              fit: BoxFit.fill,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          width: 10,
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Container(
                                                padding: EdgeInsets.all(14),
                                                margin: EdgeInsets.only(bottom: 5),
                                                decoration: BoxDecoration(
                                                  color: AppColors.homeBackGround,
                                                  borderRadius: BorderRadius.only(
                                                    topRight: Radius.circular(10),
                                                    bottomRight:
                                                        Radius.circular(10),
                                                    bottomLeft: Radius.circular(10),
                                                  ),
                                                ),
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    InkWell(
                                                      onTap: () {
                                                        if (widget.reelInfo.user!.id == LocalStorageService().loadUserModel()?.id)
                                                          return;
                                                        stopAndDisposeVideo();

                                                        Navigator.pushNamed(
                                                          context,
                                                          Routes.profile,
                                                          arguments:
                                                              ProfileArguments(
                                                            userId: state
                                                                .ReelComments![
                                                                    index]
                                                                .user!
                                                                .id!,
                                                          ),
                                                        );
                                                      },
                                                      child: Text(
                                                        state.ReelComments![index]
                                                            .user!.name!,
                                                        style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.w700),
                                                      ),
                                                    ),
                                                    Text(
                                                      state.ReelComments![index]
                                                          .comment!,
                                                      style: TextStyle(
                                                          fontSize: 12,
                                                          color: AppColors.Grey),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Row(
                                                children: [
                                                  Text(
                                                    durationWord.getDurationWord(
                                                        state.ReelComments![index]
                                                            .duration),
                                                    style: TextStyle(
                                                      color: AppColors.Grey,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                  Spacer(),
                                                  if (widget.currentUser.id !=
                                                      state.ReelComments![index]
                                                          .user?.id)
                                                    InkWell(
                                                      onTap: () {
                                                        if (state
                                                                .ReelComments![
                                                                    index]
                                                                .liked ??
                                                            false) {
                                                          BlocProvider.of<ReelBloc>(
                                                                  context)
                                                              .add(unlikeComment(
                                                                  context,
                                                                  state
                                                                          .ReelComments![
                                                                              index]
                                                                          .id ??
                                                                      0));
                                                        } else {
                                                          BlocProvider.of<ReelBloc>(
                                                                  context)
                                                              .add(likeComment(
                                                                  context,
                                                                  state
                                                                          .ReelComments![
                                                                              index]
                                                                          .id ??
                                                                      0));
                                                        }
                                                      },
                                                      child: Row(
                                                        children: [
                                                          SvgIcon(
                                                            state.ReelComments![index]
                                                                        .liked ??
                                                                    false
                                                                ? SvgIcons.liked
                                                                : SvgIcons.like,
                                                            size: 34,
                                                          ),
                                                          SizedBox(
                                                            width: 5,
                                                          ),
                                                          Text(
                                                            state
                                                                        .ReelComments![
                                                                            index]
                                                                        .liked ??
                                                                    false
                                                                ? getLang(context,
                                                                    LangKey.liked)
                                                                : getLang(context,
                                                                    LangKey.like),
                                                            style: TextStyle(
                                                                fontSize: 12,
                                                                color: state
                                                                            .ReelComments![
                                                                                index]
                                                                            .liked ??
                                                                        false
                                                                    ? AppColors.font
                                                                    : AppColors
                                                                        .Grey),
                                                          )
                                                        ],
                                                      ),
                                                    ),
                                                  if (widget.currentUser.id ==
                                                      state.ReelComments?[index]
                                                          .user?.id)
                                                    Row(
                                                      children: [
                                                        InkWell(
                                                          onTap: () {
                                                            commentController
                                                                .text = state
                                                                    .ReelComments![
                                                                        index]
                                                                    .comment ??
                                                                '';
                                                            editId = state
                                                                    .ReelComments![
                                                                        index]
                                                                    .id ??
                                                                0;
                                                          },
                                                          child: Text(
                                                            getLang(context,
                                                                LangKey.Edit),
                                                            style: TextStyle(
                                                              color: AppColors.Grey,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        ),
                                                        SizedBox(
                                                          width: 14,
                                                        ),
                                                        InkWell(
                                                          onTap: () {
                                                            showDialog(
                                                              context: context,
                                                              builder: (context1) {
                                                                return CustomDialogBox(
                                                                  check: false,
                                                                  title: getLang(
                                                                      context1,
                                                                      LangKey
                                                                          .areYouSureToDelete),
                                                                  textInButton:
                                                                      getLang(
                                                                          context1,
                                                                          LangKey
                                                                              .yes),
                                                                  textInButton2:
                                                                      getLang(
                                                                          context1,
                                                                          LangKey
                                                                              .no),
                                                                  callback: () {
                                                                    Navigator.pop(
                                                                        context1);

                                                                    BlocProvider.of<
                                                                                ReelBloc>(
                                                                            context)
                                                                        .add(
                                                                      removeComment(
                                                                          context,
                                                                          state
                                                                              .ReelComments![
                                                                                  index]
                                                                              .id!,
                                                                          Reel.id ??
                                                                              0),
                                                                    );
                                                                  },
                                                                  callback2: () {
                                                                    Navigator.pop(
                                                                        context1);
                                                                  },
                                                                  icon: Icons.info,
                                                                );
                                                              },
                                                            );
                                                          },
                                                          child: Text(
                                                            getLang(context,
                                                                LangKey.Delete),
                                                            style: TextStyle(
                                                              color: AppColors
                                                                  .redColor,
                                                              fontSize: 12,
                                                            ),
                                                          ),
                                                        )
                                                      ],
                                                    ),
                                                ],
                                              )
                                            ],
                                          ),
                                        )
                                      ],
                                    );
                                  },
                                  separatorBuilder: (context, index) {
                                    return SizedBox(
                                      height: 24,
                                    );
                                  },
                                  itemCount: state.ReelComments!.length);
                          },
                        ),
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      Container(
                        height: 70,
                        padding: EdgeInsets.only(
                            left: 14, right: 14, top: 12, bottom: 12),
                        decoration: BoxDecoration(
                          color: AppColors.whiteColor,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.blackColor.withOpacity(0.1),
                              blurRadius: 4,
                              spreadRadius: 0.1,
                              offset: Offset(0, 0),
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                height: 70,
                                decoration: BoxDecoration(),
                                child: Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme: ThemeData().colorScheme.copyWith(
                                          primary: AppColors.font,
                                        ),
                                  ),
                                  child: TextFormField(
                                    //textInputAction: widget.textInputAction,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.fontDark,
                                    ),
                                    controller: commentController,
                                    decoration: InputDecoration(
                                      //suffixIcon: widget.suffixIcon,
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: AppColors.whiteColor,
                                          width: 0,
                                        ),
                                      ),
                                      disabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: AppColors.whiteColor,
                                          width: 0,
                                        ),
                                      ),
                                      errorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: AppColors.redColor,
                                          width: 1,
                                        ),
                                      ),
                                      focusedErrorBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: AppColors.redColor,
                                          width: 1,
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(10),
                                        borderSide: BorderSide(
                                          color: AppColors.whiteColor,
                                          width: 0,
                                        ),
                                      ),
                                      focusColor: AppColors.redColor,
                                      hintStyle: TextStyle(
                                        color: AppColors.lightGrey,
                                      ),
                                      filled: true,
                                      fillColor: AppColors.homeBackGround,
                                      //alignLabelWithHint: true,
                                      hintText: getLang(
                                          context, LangKey.WriteYourCommentHere),
                                      contentPadding:
                                          EdgeInsets.only(top: 15, left: 15),
                                      labelStyle: TextStyle(
                                        fontSize: 14,
                                        color: AppColors.Grey,
                                        fontWeight: FontWeight.w400,
                                        height: 2,
                                      ),
                                    ),
                                    /*validator: widget.validatorFun,
                          readOnly: widget.isReadOnly,
                          enabled: widget.isEnabled,
                          onTap: widget.onTapFun,
                          maxLines: widget.maxLines,
                                     */
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              width: 14,
                            ),
                            InkWell(
                              onTap: () {
                                if (commentController.text != "") {
                                  if (editId > 0) {
                                    _bloc.add(
                                        updateComment(context, editId,
                                            commentController.text));
                                    editId = 0;
                                    commentController.clear();
                                  } else {
                                    _bloc.add(
                                      createComment(
                                        context,
                                        Reel.id ?? 0,
                                        commentController.text,
                                      ),
                                    );
                                    commentController.clear();
                                  }
                                }
                              },
                              child: Transform.scale(
                                scale: isArabic ? -1 : 1,
                                child: SvgIcon(
                                  SvgIcons.send,
                                  size: 24,
                                ),
                              ),
                            )
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 14,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Future<dynamic> optionsMyReel(
      BuildContext context, ReelState state, int index) {
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      context: context,
      builder: (context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return Container(
              clipBehavior: Clip.hardEdge,
              padding: EdgeInsets.symmetric(horizontal: 5),
              //height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: ListView(
                shrinkWrap: true,
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                children: [
                  ButomModelSheetHeader(
                    context,
                    getLang(context, LangKey.Options),
                  ),
                  SizedBox(
                    height: 8,
                  ),
                  InkWell(
                    overlayColor:
                        MaterialStateProperty.all(AppColors.transparent),
                    onTap: () {
                      Navigator.pop(context1);
                      UpdateReel(context, state, index);
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          SvgIcon(
                            SvgIcons.edit,
                            size: 24,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            getLang(context, LangKey.Edit),
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  InkWell(
                    overlayColor:
                        MaterialStateProperty.all(AppColors.transparent),
                    onTap: () {
                      showDialog(
                        context: context,
                        builder: (context1) {
                          return CustomDialogBox(
                            check: false,
                            title:
                                getLang(context1, LangKey.areYouSureToDelete),
                            textInButton: getLang(context1, LangKey.yes),
                            textInButton2: getLang(context1, LangKey.no),
                            callback: () {
                              Navigator.of(context).pop();
                              BlocProvider.of<ReelBloc>(context).add(
                                removeReel(context, state.Reels[index].id!),
                              );
                            },
                            callback2: () {
                              Navigator.pop(context1);
                              Navigator.pop(context1);
                            },
                            icon: Icons.info,
                          );
                        },
                      );
                    },
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          SvgIcon(
                            SvgIcons.delete,
                            size: 24,
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Text(
                            getLang(context, LangKey.Delete),
                            style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 16,
                                color: AppColors.redColor),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<dynamic> UpdateReel(BuildContext context, ReelState state, int index) {
    TextEditingController Captioncontroller =
        new TextEditingController(text: state.Reels[index].content);
    AddPostBloc bloc = new AddPostBloc();
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      builder: (context) {
        return CreateFeedContent(
          homeContext: context,
          currentUser: widget.currentUser,
          isAdd: false,
          bloc: bloc,
          bloc3: widget.bloc,
          currentMedia: state.Reels[index],
          PostContentController: Captioncontroller,
          type: MediaTypes.reel,
        );
      },
    );
  }
/*
  Future<dynamic> UpdateReel1(
      BuildContext context, ReelState state, int index) {
    /*
    setState(() {
      state.AtSignUsersListHeight = 0;
      state.AtSignUsersListTopPostion = 148;
    });
    */

    TextEditingController? ReelContentController =
        new TextEditingController(text: state.Reels[index].content);
    //context.read<PostBloc>().add(SetAtSignUsersList(0, 148));
    //context.read<PostBloc>().add(SetCurrentKey(""));
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      builder: (context) {
        return BlocProvider.value(
          value: widget.bloc,
          child: BlocBuilder<ReelBloc, ReelState>(
            builder: (context, state) {
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Container(
                    clipBehavior: Clip.hardEdge,
                    padding: EdgeInsets.only(
                      right: 5,
                      left: 5,
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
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
                            context, getLang(context, LangKey.UpdateReel)),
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
                                    imageUrl: widget.currentUser.avatar!,
                                  )
                                  //Image.asset(Assets.company),
                                  ),
                            ),
                            SizedBox(
                              width: 15,
                            ),
                            Text(
                              widget.currentUser.name!,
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
                        BlocBuilder<ReelBloc, ReelState>(
                          builder: (context, state1) {
                            return CustomTextFormField(
                              type: 3,
                              controller: ReelContentController,
                              labelText: "",
                              maxLines: null,
                              validatorFun: (p0) {
                                return "";
                              },
                              onDetectionTypedFun: (p0) {
                                //context.read<HomeBlocs>().add(Emit());
                                return "";
                              },
                              onDetectionFinishedFun: () {
                                print("Finished");

                                //setState(() {
                                //});

                                //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                //context.read<ReelBloc>().add(Emit());
                              },
                            );
                          },
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        BlocBuilder<ReelBloc, ReelState>(
                          builder: (context, state1) {
                            return CustomeElevatedButton(
                                text: getLang(context, LangKey.UpdateReel),
                                type: 3,
                                child: state1.LoadingUpdate!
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
                                  if (state1.LoadingUpdate!) {
                                    return;
                                  }
                                  String caption = ReelContentController.text;
                                  List<TagModel> Tags =
                                      Tag.GetTagsFromCaption(caption);
                                  BlocProvider.of<ReelBloc>(context).add(
                                    UpdateReelEvent(context,
                                        state1.Reels[index].id!, caption, Tags),
                                  );
                                });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
*/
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
            child: const SizedBox.shrink()),
        GestureDetector(
          onTap: () {
            controller.value.isPlaying ? controller.pause() : controller.play();
          },
        ),
        /*
        Align(
          alignment: Alignment.topLeft,
          child: PopupMenuButton<Duration>(
            initialValue: controller.value.captionOffset,
            tooltip: 'Caption Offset',
            onSelected: (Duration delay) {
              controller.setCaptionOffset(delay);
            },
            itemBuilder: (BuildContext context) {
              return <PopupMenuItem<Duration>>[
                for (final Duration offsetDuration in _exampleCaptionOffsets)
                  PopupMenuItem<Duration>(
                    value: offsetDuration,
                    child: Text('${offsetDuration.inMilliseconds}ms'),
                  )
              ];
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                // Using less vertical padding as the text is also longer
                // horizontally, so it feels like it would need more spacing
                // horizontally (matching the aspect ratio of the video).
                vertical: 12,
                horizontal: 16,
              ),
              child: Text('${controller.value.captionOffset.inMilliseconds}ms'),
            ),
          ),
        ),
        Align(
          alignment: Alignment.topRight,
          child: PopupMenuButton<double>(
            initialValue: controller.value.playbackSpeed,
            tooltip: 'Playback speed',
            onSelected: (double speed) {
              controller.setPlaybackSpeed(speed);
            },
            itemBuilder: (BuildContext context) {
              return <PopupMenuItem<double>>[
                for (final double speed in _examplePlaybackRates)
                  PopupMenuItem<double>(
                    value: speed,
                    child: Text('${speed}x'),
                  )
              ];
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(
                // Using less vertical padding as the text is also longer
                // horizontally, so it feels like it would need more spacing
                // horizontally (matching the aspect ratio of the video).
                vertical: 12,
                horizontal: 16,
              ),
              child: Text('${controller.value.playbackSpeed}x'),
            ),
          ),
        ),
      */
      ],
    );
  }
}
