// ignore_for
// ignore_for_file: must_be_immutable

import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/StoryDetails/bloc/story_bloc.dart';
import 'package:hashi/ui/Pages/StoryDetails/bloc/story_event.dart';
import 'package:hashi/ui/Pages/StoryDetails/bloc/story_state.dart';
import 'package:hashi/ui/Widgets/InteractiveList/InteractiveList.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/OptionsPublic.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/custon_dialog_box.dart';
import 'package:hashi/ui/Widgets/story_view.dart';
import 'package:hashtagable/hashtagable.dart';
import 'package:story_view/controller/story_controller.dart';
import 'package:story_view/utils.dart';
import 'package:story_view/widgets/story_image.dart';
import 'package:story_view/widgets/story_video.dart';

import 'package:hashi/constants/duration.dart';

import '../../Widgets/user_type_container/user_type_widget.dart';

class StoryDetails extends StatefulWidget {
  FileArguments arguments;
  StoryDetails({super.key, required this.arguments});

  @override
  State<StoryDetails> createState() => _StoryDetailsState();
}

class _StoryDetailsState extends State<StoryDetails> {
  final storyController = StoryController();
  TextEditingController? Captioncontroller;
  bool formatError = true;

  UserModel currentUser = LocalStorageService().loadUserModel()!;
  final currentIndex = ValueNotifier(0);
  bool isArabic = LocalStorageService().language == 'ar';

  AnimationController? _animationController;
  Timer? _nextDebouncer;
  StreamSubscription<PlaybackState>? _playbackSubscription;

  VerticalDragInfo? verticalDragInfo;

  void _clearDebouncer() {
    _nextDebouncer?.cancel();
    _nextDebouncer = null;
  }

  void _removeNextHold() {
    _nextDebouncer?.cancel();
    _nextDebouncer = null;
  }

  void _holdNext() {
    _nextDebouncer?.cancel();
    _nextDebouncer = Timer(Duration(milliseconds: 500), () {});
  }

  List<UserModel> usersList = [];
  late int selectedPage;
  late final PageController _pageController;
  int currentStory = 0;
  String firstHalf = "";
  String secondHalf = "";
  bool flag = true;
  @override
  void initState() {
    usersList = widget.arguments.users ?? [];
    selectedPage = widget.arguments.currentIndex ?? 0;
    _pageController = PageController(initialPage: selectedPage);
    Captioncontroller = new TextEditingController(text: '');

    this._playbackSubscription =
        storyController.playbackNotifier.listen((playbackStatus) {
      switch (playbackStatus) {
        case PlaybackState.play:
          _removeNextHold();
          this._animationController?.forward();
          break;

        case PlaybackState.pause:
          _holdNext(); // then pause animation
          this._animationController?.stop(canceled: false);
          break;

        case PlaybackState.next:
          _removeNextHold();
          break;

        case PlaybackState.previous:
          int index = usersList[selectedPage]
              .stories!
              .indexWhere((element) => element.id == currentStory);
          if (index == 0) {
            if (selectedPage > 0) {
              selectedPage--;
              _pageController.animateToPage(
                selectedPage,
                duration: Duration(milliseconds: 400),
                curve: Curves.easeInOut,
              );
            }
          }
          _removeNextHold();
          break;
      }
    });
    super.initState();
  }

  @override
  void dispose() {
    storyController.dispose();
    _clearDebouncer();

    _animationController?.dispose();
    _playbackSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var mdw = MediaQuery.of(context).size.width;
    var mdh = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: PageView.builder(
        controller: _pageController,
        onPageChanged: (page) {},
        itemCount: widget.arguments.users == null ? 1 : usersList.length,
        itemBuilder: (context, index) {
          return BlocProvider(
            create: (context) => StoryBloc()
              ..add(getStories(context, widget.arguments.users,
                  widget.arguments.userId ?? 0, index, 1)),
            child: BlocBuilder<StoryBloc, StoryState>(
              builder: (context, state) {
                if (widget.arguments.users != null) {
                  state.currentState = StateEnum.start;
                }
                return Column(
                  children: [
                    Container(
                      height: mdh,
                      child: Container(
                        child: state.currentState == StateEnum.loading
                            ? Center(
                                child: CircularProgressIndicator(
                                  color: AppColors.font,
                                ),
                              )
                            : StoryView(
                                storyItems: List.generate(
                                  widget.arguments.users == null
                                      ? state.stories.length
                                      : usersList[index].stories!.length,
                                  (index1) {
                                    if (widget.arguments.users == null) {
                                      if (state.stories[index1].attachments !=
                                              null &&
                                          state.stories[index1].attachments!
                                                  .length >
                                              0 &&
                                          state.stories[index1].attachments![0]
                                                  .asset !=
                                              null) {
                                        return story(
                                            state.stories[index1],
                                            state.stories[index1].user!,
                                            context,
                                            mdw,
                                            state.stories[index1]
                                                    .attachments![0].type ==
                                                "VIDEO");
                                      } else {
                                        return StoryItem(
                                          SizedBox(),
                                          duration: Duration(seconds: 0),
                                          shown: true,
                                        );
                                      }
                                    } else {
                                      if (usersList[index]
                                                  .stories![index1]
                                                  .attachments !=
                                              null &&
                                          usersList[index]
                                                  .stories![index1]
                                                  .attachments!
                                                  .length >
                                              0 &&
                                          usersList[index]
                                                  .stories![index1]
                                                  .attachments![0]
                                                  .asset !=
                                              null) {
                                        return story(
                                            usersList[index].stories![index1],
                                            usersList[index],
                                            context,
                                            mdw,
                                            usersList[index]
                                                    .stories![index1]
                                                    .attachments![0]
                                                    .type ==
                                                "VIDEO");
                                      } else {
                                        return StoryItem(
                                          SizedBox(),
                                          duration: Duration(seconds: 0),
                                          shown: true,
                                        );
                                      }
                                    }
                                  },
                                ),
                                onStoryShow: (s) {
                                  // salek disabled story view
                                  // print("Showing a story");
                                  // String key = s.view.key.toString();
                                  // String storyId = key.substring(
                                  //     key.indexOf("'") + 1,
                                  //     key.lastIndexOf("'"));
                                  // print(storyId);
                                  // currentStory = int.parse(storyId);
                                  // BlocProvider.of<StoryBloc>(context)
                                  //     .add(setStoryViewed(int.parse(storyId)));
                                },
                                onComplete: () {
                                  print("Completed a cycle");
                                  print(usersList.length - 1);
                                  print(selectedPage);
                                  if (selectedPage == usersList.length - 1 ||
                                      usersList.length == 0)
                                    Navigator.of(context).pop();
                                  else {
                                    selectedPage++;
                                    _pageController.animateToPage(
                                      selectedPage,
                                      duration: Duration(milliseconds: 400),
                                      curve: Curves.easeInOut,
                                    );
                                  }
                                },
                                progressPosition: ProgressPosition.top,
                                repeat: false,
                                controller: storyController,
                              ),
                      ),
                    ),
                  ],
                );
              },
            ),
          );
        },
      ),
    );
  }

  StoryItem story(MediaModel story, UserModel user, BuildContext context,
      double mdw, bool isVedio) {
    List<String> content = ContentProccess(story.content ?? '');
    firstHalf = content[0];
    secondHalf = content[1];

    return StoryItem(
      Container(
        key: Key(story.id.toString()),
        color: Colors.black,
        child: Stack(
          children: <Widget>[
            if (isVedio)
              StoryVideo.url(
                story.attachments![0].asset ?? '',
                controller: storyController,
              )
            else
              StoryImage.url(
                story.attachments![0].asset ?? '',
                controller: storyController,
                fit: BoxFit.contain,
              ),
            Align(
                alignment: Alignment.centerRight,
                heightFactor: 1,
                child: GestureDetector(
                  onTapDown: (details) {
                    storyController.pause();
                  },
                  onTapCancel: () {
                    storyController.play();
                  },
                  onTapUp: (details) {
                    // if debounce timed out (not active) then continue anim
                    if (_nextDebouncer?.isActive == false) {
                      storyController.play();
                    } else {
                      storyController.next();
                    }
                  },
                  onVerticalDragStart: (details) {
                    //storyController.pause();
                  },
                  onVerticalDragCancel: () {
                    //storyController.play();
                  },
                  onVerticalDragUpdate: (details) {
                    if (verticalDragInfo == null) {
                      verticalDragInfo = VerticalDragInfo();
                    }

                    verticalDragInfo!.update(details.primaryDelta!);
                    double velocity = details.delta.dy;
                    if (velocity < 15) {
                      Navigator.pop(context);
                    }
                    // TODO: provide callback interface for animation purposes
                  },
                  onVerticalDragEnd: (details) {
                    storyController.play();
                    // finish up drag cycle
                    verticalDragInfo = null;
                  },
                )),
            Align(
              alignment: Alignment.centerLeft,
              heightFactor: 1,
              child: SizedBox(
                  child: GestureDetector(onTap: () {
                    storyController.previous();
                  }),
                  width: 70),
            ),
            Visibility(
              visible: currentUser.id == story.user!.id!,
              child: Positioned(
                top: 65,
                left: 15,
                child: InkWell(
                  onTap: () async {
                    storyController.pause();
                    await InteractiveList(
                        context, currentUser, story, MediaTypes.story, true);
                    storyController.play();
                  },
                  child: Container(
                    height: 30,
                    width: 90,
                    decoration: BoxDecoration(
                      color: AppColors.lightGrey,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Center(
                      child: Text(
                        story.views_count.toString() +
                            ' ' +
                            getLang(context, LangKey.Views),
                        style: TextStyle(
                            color: AppColors.whiteColor, fontSize: 12),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            BlocBuilder<StoryBloc, StoryState>(
              builder: (context, state) {
                return Positioned(
                  top: 65,
                  right: 15,
                  child: InkWell(
                    onTap: () async {
                      storyController.pause();
                      if (currentUser.id == story.user!.id!) {
                        await optionsMyStory(context, story);
                      } else {
                        bool followDetect = story.user!.following!;
                        await optionsPuplic(
                            context, currentUser, story, MediaTypes.story,false);

                        if (followDetect != story.user!.following!) {
                          BlocProvider.of<StoryBloc>(context).add(
                              EmitList(story.user!.id, story.user!.following));
                        }
                      }
                      storyController.play();
                    },
                    child: Container(
                      height: 40,
                      width: 40,
                      decoration: BoxDecoration(
                        color: AppColors.blackColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: SvgIcon(
                        SvgIcons.OptionsWhite,
                        size: 24,
                      ),
                    ),
                  ),
                );
              },
            ),
            Positioned(
              bottom: 15,
              left: 15,
              right: 15,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  /*
                  InkWell(
                    onTap: () async {
                      storyController.pause();
                      await showLikes(context, story);
                      storyController.play();
                    },
                    child: Column(
                      children: [
                        SvgIcon(
                          SvgIcons.likeWhite,
                          size: 20,
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          story.likes_count.toString(),
                          style: TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  InkWell(
                    onTap: () async {
                      storyController.pause();
                      await optionsComments(context);
                      storyController.play();
                    },
                    child: Column(
                      children: [
                        SvgIcon(
                          SvgIcons.commentWhite,
                          size: 20,
                        ),
                        SizedBox(
                          height: 5,
                        ),
                        Text(
                          story.comments_count.toString(),
                          style: TextStyle(
                              color: AppColors.whiteColor,
                              fontSize: 14,
                              fontWeight: FontWeight.w600),
                        )
                      ],
                    ),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  SvgIcon(
                    SvgIcons.shareWhite,
                    size: 20,
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  */
                  SizedBox(
                    width: mdw,
                    child: Row(
                      children: [
                        Container(
                          clipBehavior: Clip.hardEdge,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                          ),
                          child: CircleAvatar(
                            radius: 30,
                            child: CachedNetworkImage(
                              imageUrl: story.user!.avatar!,
                              fit: BoxFit.cover,
                              errorWidget: (context, url, error) {
                                return Container();
                              },
                            ),
                          ),
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            InkWell(
                              onTap: () {
                                if (story.user!.id == LocalStorageService().loadUserModel()?.id)
                                  return;
                                storyController.pause();
                                Navigator.pushNamed(context, Routes.profile,
                                    arguments: ProfileArguments(
                                        userId: story.user!.id!));
                              },
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  SizedBox(
                                    width: 170,
                                    child: Text(
                                      story.user!.name ?? '',
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                          color: AppColors.whiteColor),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  if (story.user?.type == AppLoginType.Business)
                                    UserTypeContainer(isBusiness: true,)
                                  else
                                    UserTypeContainer(isBusiness: false,),
                                ],
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(left: 6),
                              child: Text(story.created_since ?? "",
                                style: TextStyle(
                                    fontSize: 10, color: AppColors.whiteColor),
                              ),
                            )
                          ],
                        ),
                        Spacer(),
                        if (currentUser.id !=
                            story.user!.id) //replace with id != id
                          BlocProvider(
                            create: (context) => FollwBloc()
                              ..add(SetFollowing(
                                  context, story.user!.following ?? false)),
                            child: BlocBuilder<FollwBloc, FollowState>(
                              builder: (context, state) {
                                return InkWell(
                                  onTap: () {
                                    if (state.userFollowing!) {
                                      BlocProvider.of<FollwBloc>(context).add(
                                          UnFollowE(context, story.user!.id!));
                                      story.user!.following = false;
                                    } else {
                                      BlocProvider.of<FollwBloc>(context).add(
                                          FollowE(context, story.user!.id!));
                                      story.user!.following = true;
                                    }
                                  },
                                  child: Container(
                                    height: 35,
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 10),
                                    decoration: BoxDecoration(
                                      color: state.userFollowing!
                                          ? AppColors.whiteColor
                                              .withOpacity(0.2)
                                          : AppColors.transparent,
                                      border: Border.all(
                                          color: AppColors.whiteColor,
                                          width: 1),
                                      borderRadius: BorderRadius.circular(5),
                                    ),
                                    child: Center(
                                      child: !state.userFollowing!
                                          ? Text(
                                              '+  ' +
                                                  getLang(
                                                      context, LangKey.Follow),
                                              style: TextStyle(
                                                  fontSize: 12,
                                                  color: AppColors.whiteColor,
                                                  fontWeight: FontWeight.w600),
                                            )
                                          : Row(
                                              children: [
                                                SvgIcon(
                                                  SvgIcons.FollowingWhite,
                                                  size: 12,
                                                ),
                                                SizedBox(
                                                  width: 5,
                                                ),
                                                Text(
                                                  getLang(context,
                                                      LangKey.Following),
                                                  style: TextStyle(
                                                      fontSize: 12,
                                                      color:
                                                          AppColors.whiteColor,
                                                      fontWeight:
                                                          FontWeight.w600),
                                                )
                                              ],
                                            ),
                                    ),
                                  ),
                                );
                              },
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
                      if (story.content != null && story.content != '') {
                        Clipboard.setData(
                            ClipboardData(text: story.content ?? ''));
                        Fluttertoast.showToast(msg: 'copied to Clipboard');
                      }
                    },
                    child: Container(
                      width: mdw,
                      padding: EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: AppColors.blackColor.withOpacity(0.5),
                        borderRadius: BorderRadius.all(
                          Radius.circular(8),
                        ),
                      ),
                      child: HashTagText(
                        text: story.content == null
                            ? ''
                            : flag
                                ? (firstHalf + (secondHalf == "" ? "" : "..."))
                                : (firstHalf + secondHalf),
                        decorateAtSign: true,
                        basicStyle:
                            TextStyle(fontSize: 12, color: Colors.white),
                        decoratedStyle:
                            TextStyle(fontSize: 12, color: Colors.blue),
                        textAlign: TextAlign.start,
                        onTap: (text) {
                          if (text.startsWith("@")) {
                            int id = int.parse(story.mentions!
                                .firstWhere((element) =>
                                    element["source_text"].toString() ==
                                    text
                                        .replaceAll('@', '')
                                        .replaceAll('_', ' '))["id"]
                                .toString());
                            Navigator.pushNamed(
                              context,
                              Routes.profile,
                              arguments: ProfileArguments(
                                userId: id,
                              ),
                            );
                          } else if (text.startsWith("#")) {
                            print(text);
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
                      padding: const EdgeInsets.only(bottom: 8),
                      child: InkWell(
                        child: new Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: <Widget>[
                            new Text(
                              flag ? "read more" : "read less",
                              style: new TextStyle(color: AppColors.darkGrey),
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
            ),
          ],
        ),
      ),
      shown: false,
      duration: story.attachments![0].duration ??
          Duration(seconds: isVedio ? 30 : 10),
    );
  }

  Future<dynamic> optionsMyStory(BuildContext context, MediaModel story) {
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
                      showDialog(
                        context: context1,
                        builder: (context1) {
                          return CustomDialogBox(
                            check: false,
                            title:
                                getLang(context1, LangKey.areYouSureToDelete),
                            textInButton: getLang(context1, LangKey.yes),
                            textInButton2: getLang(context1, LangKey.no),
                            callback: () {
                              Navigator.pop(context1);

                              BlocProvider.of<StoryBloc>(context)
                                  .add(removeStory(context, story.id ?? 0));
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

  Future<dynamic> optionsComments(BuildContext context) {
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
                  left: 5,
                  right: 5,
                  bottom: MediaQuery.of(context).viewInsets.bottom),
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
                    getLang(context, LangKey.Comments),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            CircleAvatar(
                              radius: 24,
                              child: Image.asset(
                                Assets.company,
                                fit: BoxFit.fill,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    padding: EdgeInsets.all(14),
                                    margin: EdgeInsets.only(bottom: 5),
                                    decoration: BoxDecoration(
                                      color: AppColors.homeBackGround,
                                      borderRadius: BorderRadius.only(
                                        topRight: Radius.circular(10),
                                        bottomRight: Radius.circular(10),
                                        bottomLeft: Radius.circular(10),
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Sosyal burger',
                                          style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w600),
                                        ),
                                        Text(
                                          'Lorem Ipsum is simply dummy text of the printing and typesetting industry.my text ever since the 1500s',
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
                                        '3h ago',
                                        style: TextStyle(
                                          color: AppColors.Grey,
                                          fontSize: 12,
                                        ),
                                      ),
                                      Spacer(),
                                      if (index == 1)
                                        Row(
                                          children: [
                                            Text(
                                              getLang(context, LangKey.Edit),
                                              style: TextStyle(
                                                color: AppColors.Grey,
                                                fontSize: 12,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 14,
                                            ),
                                            Text(
                                              getLang(context, LangKey.Delete),
                                              style: TextStyle(
                                                color: AppColors.redColor,
                                                fontSize: 12,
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
                      itemCount: 2),
                  SizedBox(
                    height: 14,
                  ),
                  Container(
                    height: 70,
                    padding: EdgeInsets.all(14),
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
                                controller: null,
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
                          onTap: () {},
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
                  )
                ],
              ),
            );
          },
        );
      },
    );
  }
}
