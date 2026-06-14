// ignore_for_file: must_be_immutable
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/duration.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ImageShow/videoShow.dart';
import 'package:hashi/ui/Widgets/customLoading.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/user_type_container/user_type_widget.dart';
import 'package:hashtagable/hashtagable.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';

import '../../constants/Share.dart';
import 'FollowList/bloc/FollowList_bloc.dart';
import 'OptionsPublic/bloc/OptionsPublic_event.dart';
import 'FollowList/FollowList.dart';
import 'OptionsPublic/bloc/OptionsPublic_bloc.dart';
import 'customStory.dart';

class CustomPost extends StatefulWidget {
  final int imageCount;
  bool? isLiked;
  bool? pinned;
  bool? MyProfile;
  bool? FromProfile;
  UserModel? currentUser;
  void Function()? editPost;
  void Function()? pinnPost;
  void Function()? likePost;
  void Function()? deletePost;
  void Function()? likesList;
  void Function()? sharePost;
  void Function()? OptionsPublic;

  MediaModel? postContent;
  double? mdw;
  CustomPost({
    required this.imageCount,
    this.isLiked,
    this.editPost,
    this.pinnPost,
    this.pinned = false,
    this.MyProfile = null,
    this.currentUser = null,
    this.postContent = null,
    this.likePost,
    this.deletePost,
    this.likesList,
    this.sharePost,
    this.OptionsPublic,
    this.FromProfile = false,
    this.mdw,
  });

  @override
  State<CustomPost> createState() => CustomPostState();
}

class CustomPostState extends State<CustomPost> {
  late int selectedPage;
  late final PageController _pageController;
  String firstHalf = "";
  String secondHalf = "";
  bool flag = true;
  late UserModel currentUser;

  double contentHeight = 0;
  @override
  void initState() {
    selectedPage = 0;
    _pageController = PageController(initialPage: selectedPage);
    currentUser = LocalStorageService().loadUserModel()!;

    super.initState();
  }

  String getTrans(key) {
    return getLang(context, key);
  }

  int selectedReportType = -1;
  List<Map<String, dynamic>> LikeList = [
    {'name': 'Babel Solutions', 'follow': true, 'type': 'Business'},
    {'name': 'Sosyal burger', 'follow': false, 'type': 'Business'},
    {'name': 'Mohammad Rasheed', 'follow': false, 'type': 'Personal'},
  ];
  @override
  Widget build(BuildContext context) {
    List<String> content = ContentProccess(widget.postContent!.content ?? '');
    firstHalf = content[0];
    secondHalf = content[1];
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppColors.whiteColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 0.1,
            offset: Offset(0, 0),
          )
        ],
      ),
      child: ListView(
        physics: NeverScrollableScrollPhysics(),
        shrinkWrap: true,
        padding: EdgeInsets.symmetric(vertical: 14),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                widget.postContent == null
                        ? Container(
                      clipBehavior: Clip.hardEdge,
                      decoration:
                      BoxDecoration(borderRadius: BorderRadius.circular(28)),
                      child: CircleAvatar(
                          radius: 28,
                          child: Image.asset(
                            Assets.company,
                            fit: BoxFit.fill,
                          )

                      ),
                      )
                    : InkWell(
                        onTap: () {
                          if ((widget.postContent?.user?.story_count ?? 0) > 0)
                          Navigator.pushNamed(
                            context,
                            Routes.storyDetails,
                            arguments: FileArguments(
                              pickedFile: null,
                              Info: null,
                              userId: widget.postContent?.user?.id, // 44,
                            ),
                          );
                        },
                        child: CustomStory(
                          removeAddIcon: true,
                          isPosts: true,
                          isProfile: true,
                          onTapIcon: () {},
                          user: widget.postContent?.user ?? UserModel(),
                        ),
                      ),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      InkWell(
                        onTap: () {
                          if (widget.postContent != null) {
                            Navigator.pushNamed(
                              context,
                              Routes.profile,
                              arguments: ProfileArguments(
                                userId: widget.postContent!.user!.id!,
                              ),
                            );
                          }
                        },
                        child: Text(
                          widget.postContent == null
                              ? ''
                              : widget.postContent!.user?.name ?? "",
                          style: TextStyle(
                              fontWeight: FontWeight.w700, fontSize: 16),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (widget.postContent != null) ...[
                        if (widget.postContent!.user!.type == UserType.Business)
                          UserTypeContainer(isBusiness: true,)
                        else
                          UserTypeContainer(isBusiness: false,)
                      ],
                      // Text(
                      //   widget.postContent!.user!.followers_count.toString() +
                      //       ' ' +
                      //       getTrans(LangKey.Followers),
                      //   style: TextStyle(fontSize: 12, color: AppColors.Grey),
                      // ),
                      Text(widget.postContent!.created_since ?? "",
                        style: TextStyle(fontSize: 12, color: AppColors.Grey),
                      )
                    ],
                  ),
                ),
                //Spacer(),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        if (LocalStorageService().pinned != null &&
                            LocalStorageService().pinned == widget.postContent!.id)
                          Row(
                            children: [
                              InkWell(
                                onTap: () {},
                                child: SvgIcon(
                                  SvgIcons.pinned,
                                  size: 24,
                                ),
                              ),
                              SizedBox(
                                width: 14,
                              ),
                            ],
                          ),
                        Visibility(
                          visible: widget.MyProfile != null && widget.MyProfile!,
                          child: InkWell(
                            onTap: () {
                              optionsMyPostProfile(context);
                            },
                            child: SvgIcon(
                              SvgIcons.options,
                              size: 24,
                            ),
                          ),
                        ),
                        Visibility(
                          visible: widget.MyProfile != null && !widget.MyProfile!,
                          child: InkWell(
                            onTap: widget.OptionsPublic,
                            child: SvgIcon(
                              SvgIcons.options,
                              size: 24,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (widget.postContent!.user!.id != currentUser.id)...[
                      SizedBox(height: 3,),
                      Row(
                        children: [
                          BlocProvider<OptionsPublicBloc>(
                              create: (context) => OptionsPublicBloc(),
                              child: Builder(
                                  builder: (context) {
                                    return InkWell(
                                      onTap: () {
                                        if (widget.postContent!.user!.following!) {
                                          BlocProvider.of<OptionsPublicBloc>(context).add(UnFollow(context, widget.postContent!.user!.id!));
                                          setState(() {
                                            widget.postContent!.user!.following = false;
                                          });
                                          // showAlertDialog(context, widget.postContent!.user!);
                                        } else {
                                          //follow method
                                          BlocProvider.of<OptionsPublicBloc>(context).add(Follow(context, widget.postContent!.user!.id!),);
                                          setState(() {
                                            widget.postContent!.user!.following = true;
                                          });
                                        }
                                      },
                                      child: Container(
                                        width: 70,
                                        padding: EdgeInsets.only(top: 3, bottom: 3, left: 5, right: 5),
                                        decoration: BoxDecoration(
                                          color: widget.postContent!.user!
                                              .following!
                                              ? AppColors.transparent
                                              : AppColors.redColor,
                                          borderRadius:
                                          BorderRadius.circular(10),
                                          border:
                                          Border.all(
                                              color: widget.postContent!.user!
                                                  .following!
                                                  ? AppColors.darkGrey
                                                  : AppColors.redColor),
                                        ),
                                        child: Center(
                                          child: Text(
                                            widget.postContent!.user!.following!
                                                ? getLang(
                                                context, LangKey.Following)
                                                : getLang(
                                                context, LangKey.Follow),
                                            style: TextStyle(
                                              color: widget.postContent!.user!
                                                  .following!
                                                  ? AppColors.darkGrey
                                                  : AppColors.whiteColor,
                                              fontWeight: FontWeight.w400,
                                              fontSize: 12,
                                            ),
                                          ),
                                        ),
                                      ),
                                    );
                                  }
                              ))
                        ],
                      ),
                    ]
                  ],
                )
              ],
            ),
          ),
          SizedBox(
            height: 14,
          ),
          InkWell(
            onLongPress: () {
              if (widget.postContent!.content != null &&
                  widget.postContent!.content != '') {
                Clipboard.setData(ClipboardData(
                    text: widget.postContent == null
                        ? ""
                        : widget.postContent!.content ?? ""));
                Fluttertoast.showToast(msg: 'copied to Clipboard');
              }
            },
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14, right: 14, left: 14),
              child: HashTagText(
                text: widget.postContent == null
                    ? ''
                    : flag
                        ? (firstHalf + (secondHalf == "" ? "" : "..."))
                        : (firstHalf + secondHalf),
                decorateAtSign: true,
                basicStyle: TextStyle(fontSize: 14, color: Colors.black),
                decoratedStyle: TextStyle(fontSize: 16, color: Colors.blue),
                textAlign: TextAlign.start,
                onTap: (text) {
                  if (text.startsWith("@")) {
                    int id = int.parse(widget.postContent!.mentions!
                        .firstWhere((element) =>
                            element["source_text"].toString() ==
                            text.replaceAll('@', '').replaceAll('_', ' '))["id"]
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
              padding: const EdgeInsets.only(bottom: 8, right: 14, left: 14),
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
          if (widget.postContent != null)
            Column(
              children: [
                postPhotos(),
                SizedBox(
                  height: 8,
                ),
                widget.postContent!.attachments!.length <= 1
                    ? Container()
                    : Padding(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        child: PageViewDotIndicator(
                          currentItem: selectedPage,
                          count: widget.postContent!.attachments!.length,
                          unselectedColor: AppColors.lightGrey,
                          selectedColor: AppColors.font,
                          duration: const Duration(milliseconds: 200),
                          boxShape: BoxShape.rectangle,
                          borderRadius: BorderRadius.circular(6),
                          size: Size(10, 5),
                          unselectedSize: Size(5, 5),
                          alignment: Alignment.center,
                        ),
                      ),
              ],
            ),

          /*
          if (widget.postContent == null &&
              widget.postContent!.attachments!.length > 0)
            Container(
              margin: EdgeInsets.only(bottom: 14),
              height: 160,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: widget.postContent!.attachments!.length,
                itemBuilder: ((context, index) {
                  return Container(
                      clipBehavior: Clip.hardEdge,
                      height: 160,
                      width: MediaQuery.of(context).size.width / 2 - 35,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10)),
                      child: CachedNetworkImage(
                          imageUrl:
                              widget.postContent!.attachments![index].asset!));
                }),
                separatorBuilder: (context, index) {
                  return SizedBox(
                    width: 14,
                  );
                },
              ),
            ),
          */
          if (widget.imageCount == 1 && widget.postContent == null)
            Container(
              margin: EdgeInsets.only(bottom: 14),
              clipBehavior: Clip.hardEdge,
              height: 190,
              decoration:
                  BoxDecoration(borderRadius: BorderRadius.circular(10)),
              child: Image.asset(
                'assets/images/computer.png',
                fit: BoxFit.cover,
              ),
            ),
          if (widget.imageCount > 1 && widget.postContent == null)
            Container(
              margin: EdgeInsets.only(bottom: 14),
              height: 160,
              child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemBuilder: ((context, index) {
                    return Container(
                      clipBehavior: Clip.hardEdge,
                      height: 160,
                      width: MediaQuery.of(context).size.width / 2 - 35,
                      decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(10)),
                      child: Image.asset(
                        'assets/images/computer.png',
                        fit: BoxFit.cover,
                      ),
                    );
                  }),
                  separatorBuilder: (context, index) {
                    return SizedBox(
                      width: 14,
                    );
                  },
                  itemCount: widget.imageCount),
            ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                InkWell(
                    onTap: widget.likesList,
                    /*
                      widget.postContent != null ?
                        widget.likesList  :
                        showLikes(context);
                    */
                    child: Text(
                      widget.postContent != null
                          ? widget.postContent!.likes_count!.toString() +
                              '  ' +
                              getTrans(LangKey.Likes)
                          : (widget.isLiked ?? false)
                              ? '1,700  ' + getTrans(LangKey.Likes)
                              : '1,699  ' + getTrans(LangKey.Likes),
                      style: TextStyle(fontSize: 12, color: AppColors.Grey),
                    )),
                Spacer(),
                Text(
                  widget.postContent != null
                      ? widget.postContent!.comments_count!.toString() +
                          '  ' +
                          getTrans(LangKey.Comments)
                      : '1500  ' + getTrans(LangKey.Comments),
                  style: TextStyle(fontSize: 12, color: AppColors.Grey),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 14,
          ),
          Divider(
            height: 1,
            color: AppColors.lightGrey,
            thickness: 0.5,
          ),
          SizedBox(
            height: 10,
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              // mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: widget.postContent != null
                      ? widget.likePost
                      : () {
                          setState(() {
                            widget.isLiked = !(widget.isLiked ?? false);
                          });
                        },
                  child: Row(
                    children: [
                      SvgIcon(
                        widget.postContent != null
                            ? widget.postContent!.liked!
                                ? SvgIcons.liked
                                : SvgIcons.like
                            : (widget.isLiked ?? false)
                                ? SvgIcons.liked
                                : SvgIcons.like,
                        size: 34,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      // SizedBox(
                      //   width: 42,
                      //   child: Text(
                      //     widget.postContent != null
                      //         ? widget.postContent!.liked!
                      //             ? getTrans(LangKey.liked)
                      //             : getTrans(LangKey.like)
                      //         : (widget.isLiked ?? false)
                      //             ? getTrans(LangKey.liked)
                      //             : getTrans(LangKey.like),
                      //     style: TextStyle(
                      //         fontSize: 14,
                      //         color: (widget.isLiked ?? false)
                      //             ? AppColors.font
                      //             : AppColors.Grey),
                      //   ),
                      // )
                    ],
                  ),
                ),
                InkWell(
                  onTap: () {
                    if (widget.postContent != null) {
                      Navigator.pushNamed(context, Routes.postDetails,
                          arguments: PostDetailsArguments(
                              PostId: widget.postContent!.id));
                    }
                  },
                  child: Row(
                    children: [
                      SvgIcon(
                        SvgIcons.comment,
                        size: 34,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      // Text(
                      //   getTrans(LangKey.comment),
                      //   style: TextStyle(fontSize: 14, color: AppColors.Grey),
                      // )
                    ],
                  ),
                ),
                InkWell(
                  onTap: widget.sharePost,
                  child: Row(
                    children: [
                      InkWell(
                        // salek fix share
                        onTap: () async {
                          await Shares().share(widget.postContent!.share_url!);
                        },
                        child: SvgIcon(
                          SvgIcons.share,
                          size: 34,
                        ),
                      ),
                      // SizedBox(
                      //   width: 10,
                      // ),
                      // Text(
                      //   getTrans(LangKey.share),
                      //   style: TextStyle(fontSize: 14, color: AppColors.Grey),
                      // )
                    ],
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Future<dynamic> optionsMyPost(BuildContext context) {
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
                    getTrans(LangKey.Options),
                  ),
                  SizedBox(
                    height: 8,
                  ),
                  InkWell(
                    overlayColor:
                        MaterialStateProperty.all(AppColors.transparent),
                    onTap: widget.editPost,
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
                            getTrans(LangKey.Edit),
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
                    onTap:
                        widget.postContent != null ? widget.deletePost : null,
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
                            getTrans(LangKey.Delete),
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

  Future<dynamic> optionsMyPostProfile(BuildContext context) {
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
                    getTrans(LangKey.Options),
                  ),
                  SizedBox(
                    height: 8,
                  ),
                  InkWell(
                    overlayColor:
                        MaterialStateProperty.all(AppColors.transparent),
                    onTap: widget.editPost,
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
                            getTrans(LangKey.Edit),
                            style: TextStyle(
                              fontWeight: FontWeight.w400,
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Visibility(
                    visible: widget.FromProfile!,
                    child: Column(
                      children: [
                        Divider(
                          thickness: 1,
                        ),
                        InkWell(
                          overlayColor:
                              MaterialStateProperty.all(AppColors.transparent),
                          onTap: widget.pinnPost,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            child: Row(
                              children: [
                                SvgIcon(
                                  LocalStorageService().pinned != null &&
                                          LocalStorageService().pinned ==
                                              widget.postContent!.id
                                      ? SvgIcons.unpin
                                      : SvgIcons.pin,
                                  size: 24,
                                ),
                                SizedBox(
                                  width: 10,
                                ),
                                Text(
                                  LocalStorageService().pinned != null &&
                                          LocalStorageService().pinned ==
                                              widget.postContent!.id
                                      ? getTrans(LangKey.Unpin)
                                      : getTrans(LangKey.Pin),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 16,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(
                    thickness: 1,
                  ),
                  InkWell(
                    overlayColor:
                        MaterialStateProperty.all(AppColors.transparent),
                    onTap:
                        widget.postContent != null ? widget.deletePost : null,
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
                            getTrans(LangKey.Delete),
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

  Container postPhotos() {
    if (widget.postContent!.attachments?.length == 0)
      return Container();
    else
      return Container(
        height: widget.postContent!.attachments?[selectedPage].height ?? 0,
        child: PageView.builder(
          controller: _pageController,
          onPageChanged: (page) {
            setState(() {
              selectedPage = page;
            });
          },
          itemBuilder: (context, index) {
            return InkWell(
              onTap: () {
                Navigator.pushNamed(
                  context,
                  Routes.imageShow,
                  arguments: ImageArguments(
                    imageList: widget.postContent!.attachments,
                    selected: index,
                  ),
                );
              },
              child: Container(
                // salek content width changed
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                ),
                child: widget.postContent!.attachments!.length > 0
                    ? Container(
                  width: MediaQuery.of(context).size.width,
                        child: widget.postContent!.attachments![index].type ==
                                "VIDEO"
                            // salek play icon added
                            ? Stack(
                                alignment: Alignment.center,
                                children: [
                                  VideoShowWidget(
                                    attachment: widget.postContent!.attachments![index],
                                    isPaused: true,
                                  ),
                                  if (widget.postContent!.attachments![index].asset != null)
                                    Positioned(
                                      child: Icon(
                                        Icons.play_circle_fill,
                                        size: 80,
                                        color: Colors.white.withOpacity(0.8),
                                      ),
                                    ),
                                ],
                              )
                            : CachedNetworkImage(
                                progressIndicatorBuilder:
                                    (context, url, progress) =>
                                        NetworkImageLoading(),
                                errorWidget: (context, url, error) =>
                                    Container(),
                                fit: BoxFit.cover ,
                                imageUrl: widget.postContent!
                                            .attachments![index].type ==
                                        "VIDEO"
                                    ? widget.postContent!
                                            .attachments![index].poster ??
                                        ''
                                    : widget.postContent!
                                            .attachments![index].asset ??
                                        ''),
                      )
                    : Container(),
              ),
            );
          },
          itemCount: widget.postContent!.attachments?.length,
        ),
      );
  }

  Future<dynamic> showLikes(BuildContext context) {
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
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setState) {
            return Container(
              clipBehavior: Clip.hardEdge,
              padding: EdgeInsets.symmetric(horizontal: 5),
              // height: 360,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: ListView(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                children: [
                  ButomModelSheetHeader(
                    context,
                    getTrans(LangKey.Likes),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  ListView.separated(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context, index) {
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          CircleAvatar(
                            radius: 28,
                            child: Image.asset(
                              Assets.company,
                              fit: BoxFit.fill,
                            ),
                          ),
                          SizedBox(
                            width: 10,
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // salek
                              // Row(
                              //   children: [
                                  // if (LikeList[index]['type'] == 'Business')
                                  //   SvgIcon(
                                  //     SvgIcons.businessLogo,
                                  //     size: 24,
                                  //   ),
                                  Text(
                                    LikeList[index]['name'],
                                    style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16),
                                  ),
                                  if (LikeList[index]['type'] == 'Business')
                                    UserTypeContainer(isBusiness: true,)
                                  else
                                    UserTypeContainer(isBusiness: false,),
                              //   ],
                              // ),
                              Text(
                                '50,000 ' + getTrans(LangKey.Followers),
                                style: TextStyle(
                                    fontSize: 12, color: AppColors.Grey),
                              ),
                            ],
                          ),
                          Spacer(),
                          if (LikeList[index]['type'] == 'Business' &&
                              LikeList[index]['follow'])
                            InkWell(
                              onTap: () {
                                setState(() {
                                  LikeList[index]['follow'] =
                                      !LikeList[index]['follow'];
                                });
                              },
                              child: Text(
                                '+  ' + getTrans(LangKey.Follow),
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.font,
                                    fontWeight: FontWeight.w600),
                              ),
                            ),
                          if (LikeList[index]['type'] == 'Business' &&
                              !LikeList[index]['follow'])
                            InkWell(
                              onTap: () {
                                setState(() {
                                  LikeList[index]['follow'] =
                                      !LikeList[index]['follow'];
                                });
                              },
                              child: Row(
                                children: [
                                  SvgIcon(
                                    SvgIcons.followingBlue,
                                    size: 11,
                                  ),
                                  SizedBox(
                                    width: 5,
                                  ),
                                  Text(
                                    getTrans(LangKey.Following),
                                    style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.blueColor,
                                        fontWeight: FontWeight.w600),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      );
                    },
                    separatorBuilder: (context, index) {
                      return Divider();
                    },
                    itemCount: 3,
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
