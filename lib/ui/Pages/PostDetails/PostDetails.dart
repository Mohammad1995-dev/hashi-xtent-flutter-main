import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/Share.dart';
import 'package:hashi/constants/Tag.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/duration.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ImageShow/videoShow.dart';
import 'package:hashi/ui/Pages/PostDetails/bloc/post_bloc.dart';
import 'package:hashi/ui/Pages/PostDetails/bloc/post_event.dart';
import 'package:hashi/ui/Pages/PostDetails/bloc/post_state.dart';
import 'package:hashi/ui/Widgets/InteractiveList/InteractiveList.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/OptionsPublic.dart';
import 'package:hashi/ui/Widgets/customLoading.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';
import 'package:hashi/ui/Widgets/custon_dialog_box.dart';
import 'package:hashtagable/hashtagable.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';
import 'package:video_player/video_player.dart';

import '../../Widgets/user_type_container/user_type_widget.dart';

// ignore: must_be_immutable
class PostDetails extends StatefulWidget {
  PostDetailsArguments arguments;
  PostDetails({super.key, required this.arguments});

  @override
  State<PostDetails> createState() => _PostDetailsState();
}

class _PostDetailsState extends State<PostDetails> {
  //bool isLiked = false;
  List<Map<String, dynamic>> LikeList = [
    {'name': 'Babel Solutions', 'follow': true, 'type': 'Business'},
    {'name': 'Sosyal burger', 'follow': false, 'type': 'Business'},
    {'name': 'Mohammad Rasheed', 'follow': false, 'type': 'Personal'},
  ];

  late final PostBloc _bloc;
  late int selectedPage;
  late final PageController _pageController;
  ScrollController maimListController = ScrollController();
  TextEditingController commentController = new TextEditingController();
  int editId = 0;
  UserModel currentUser = LocalStorageService().loadUserModel()!;
  String firstHalf = "";
  String secondHalf = "";
  bool flag = true;
  double contentHeight = 0;
  bool postCommentsTimer = true;
  int secondsNew = 100;
  late Timer _timer;
  int _page = 1;
  @override
  void initState() {
    _bloc = PostBloc();
    selectedPage = 0;
    _pageController = PageController(initialPage: selectedPage);
    _timer = Timer.periodic(Duration(milliseconds: secondsNew), (Timer t) {
      if(postCommentsTimer){
        _bloc.add(getPostComments(context, widget.arguments.PostId!, _page));
        _page++;
        secondsNew = 1000;
      }
    });
    _bloc.add(getPostDetails(context, widget.arguments.PostId!));
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    @override
    void dispose() {
      _timer.cancel(); // تأكد من إلغاء المؤقت عند التخلص من الصفحة
      _bloc.close();
      super.dispose();
    }

    bool isArabic = LocalStorageService().language == 'ar';

    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<PostBloc, PostState>(
        builder: (context, state) {
          if (state.currentState == StateEnum.loading)
            return Center(
                child: CircularProgressIndicator(
              color: AppColors.font,
            ));
          else {
            List<String> content =
                ContentProccess(state.postDetails!.content ?? '');
            firstHalf = content[0];
            secondHalf = content[1];
            return Scaffold(
              backgroundColor: AppColors.homeBackGround,
              body: Stack(
                children: [
                  ListView(
                    controller: maimListController,
                    padding: EdgeInsets.only(
                        left: 14, right: 14, bottom: 14, top: 40),
                    physics: BouncingScrollPhysics(),
                    children: [
                      SizedBox(
                        height: 102,
                      ),
                      Column(
                        children: [
                          Container(
                            clipBehavior: Clip.hardEdge,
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
                            child: ListView(
                              physics: NeverScrollableScrollPhysics(),
                              shrinkWrap: true,
                              padding: EdgeInsets.symmetric(vertical: 14),
                              children: [
                                InkWell(
                                  onLongPress: () {
                                    if (state.postDetails!.content != null &&
                                        state.postDetails!.content != '') {
                                      Clipboard.setData(ClipboardData(
                                          text: state.postDetails == null
                                              ? ""
                                              : state.postDetails!.content ??
                                                  ''));
                                      Fluttertoast.showToast(
                                          msg: 'copied to Clipboard');
                                    }
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.only(
                                        bottom: 14, right: 14, left: 14),
                                    child: HashTagText(
                                      text: flag
                                          ? (firstHalf +
                                              (secondHalf == "" ? "" : "..."))
                                          : (firstHalf + secondHalf),
                                      decorateAtSign: true,
                                      basicStyle: TextStyle(
                                          fontSize: 16, color: Colors.black),
                                      decoratedStyle: TextStyle(
                                          fontSize: 16, color: Colors.blue),
                                      textAlign: TextAlign.start,
                                      onTap: (text) {
                                        if (text.startsWith("@")) {
                                          int id = int.parse(state
                                              .postDetails!.mentions!
                                              .firstWhere((element) =>
                                                  element["source_text"]
                                                      .toString() ==
                                                  text
                                                      .replaceAll('@', '')
                                                      .replaceAll(
                                                          '_', ' '))["id"]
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
                                    padding: const EdgeInsets.only(
                                        bottom: 8, right: 14, left: 14),
                                    child: InkWell(
                                      child: new Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: <Widget>[
                                          new Text(
                                            flag ? "read more" : "read less",
                                            style: new TextStyle(
                                                color: AppColors.darkGrey),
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
                                postPhotos(state),
                                SizedBox(
                                  height: 8,
                                ),
                                state.postDetails!.attachments!.length <= 1
                                    ? Container()
                                    : Padding(
                                        padding: EdgeInsets.symmetric(
                                            horizontal: 14),
                                        child: PageViewDotIndicator(
                                          currentItem: selectedPage,
                                          count: state
                                              .postDetails!.attachments!.length,
                                          unselectedColor: AppColors.lightGrey,
                                          selectedColor: AppColors.font,
                                          duration:
                                              const Duration(milliseconds: 200),
                                          boxShape: BoxShape.rectangle,
                                          borderRadius:
                                              BorderRadius.circular(6),
                                          size: Size(10, 5),
                                          unselectedSize: Size(5, 5),
                                          alignment: Alignment.center,
                                        ),
                                      ),
                                Padding(
                                  padding: EdgeInsets.symmetric(horizontal: 14),
                                  child: Row(
                                    children: [
                                      InkWell(
                                          onTap: () {
                                            if (state
                                                    .postDetails!.likes_count! >
                                                0) {
                                              InteractiveList(
                                                  context,
                                                  currentUser,
                                                  state.postDetails!,
                                                  MediaTypes.post,
                                                  false);
                                            }
                                          },
                                          child: Text(
                                            state.postDetails!.likes_count
                                                    .toString() +
                                                '  ' +
                                                getTrans(LangKey.Likes),
                                            style: TextStyle(
                                                fontSize: 12,
                                                color: AppColors.Grey),
                                          )),
                                      Spacer(),
                                      Text(
                                        state.postDetails!.comments_count
                                                .toString() +
                                            '  ' +
                                            getTrans(LangKey.Comments),
                                        style: TextStyle(
                                            fontSize: 12,
                                            color: AppColors.Grey),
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
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      InkWell(
                                        onTap: () {
                                          if (state.postDetails!.liked ??
                                              false) {
                                            BlocProvider.of<PostBloc>(context)
                                                .add(unlikePost(context,
                                                    widget.arguments.PostId!));
                                          } else {
                                            BlocProvider.of<PostBloc>(context)
                                                .add(likePost(context,
                                                    widget.arguments.PostId!));
                                          }
                                        },
                                        child: Row(
                                          children: [
                                            SvgIcon(
                                              state.postDetails!.liked ?? false
                                                  ? SvgIcons.liked
                                                  : SvgIcons.like,
                                              size: 34,
                                            ),
                                            SizedBox(
                                              width: 10,
                                            ),
                                            SizedBox(
                                              width: 42,
                                              child: Text(
                                                state.postDetails!.liked ??
                                                        false
                                                    ? getTrans(LangKey.liked)
                                                    : getTrans(LangKey.like),
                                                style: TextStyle(
                                                    fontSize: 14,
                                                    color: state.postDetails!
                                                                .liked ??
                                                            false
                                                        ? AppColors.font
                                                        : AppColors.Grey),
                                              ),
                                            )
                                          ],
                                        ),
                                      ),
                                      Row(
                                        children: [
                                          SvgIcon(
                                            SvgIcons.comment,
                                            size: 34,
                                          ),
                                          SizedBox(
                                            width: 10,
                                          ),
                                          Text(
                                            getTrans(LangKey.comment),
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.Grey),
                                          )
                                        ],
                                      ),
                                      InkWell(
                                        onTap: () async {
                                          await Shares().share(
                                              state.postDetails!.share_url!);
                                        },
                                        child: Row(
                                          children: [
                                            InkWell(
                                              onTap: () {},
                                              child: SvgIcon(
                                                SvgIcons.share,
                                                size: 34,
                                              ),
                                            ),
                                            SizedBox(
                                              width: 10,
                                            ),
                                            Text(
                                              getTrans(LangKey.share),
                                              style: TextStyle(
                                                  fontSize: 14,
                                                  color: AppColors.Grey),
                                            )
                                          ],
                                        ),
                                      )
                                    ],
                                  ),
                                ),
                                Visibility(
                                  visible: state.postComments!.length > 0,
                                  child: SizedBox(
                                    height: 10,
                                  ),
                                ),
                                Visibility(
                                  visible: state.postComments!.length > 0,
                                  child: Divider(
                                    height: 1,
                                    color: AppColors.lightGrey,
                                    thickness: 0.5,
                                  ),
                                ),
                                Visibility(
                                  visible: false/*(state.postCommentsLoading ==
                                      StateEnum.loading)*/,
                                  child: Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.font,
                                      ),
                                    ),
                                  ),
                                ),
                                Visibility(
                                  visible: true/*(state.postCommentsLoading ==
                                      StateEnum.Success)*/,
                                  child: commentsList(state, getTrans),
                                )
                              ],
                            ),
                          )
                        ],
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      Container(
                        //height: 70,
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
                                //height: 70,
                                decoration: BoxDecoration(),
                                child: Theme(
                                  data: Theme.of(context).copyWith(
                                    colorScheme:
                                        ThemeData().colorScheme.copyWith(
                                              primary: AppColors.font,
                                            ),
                                  ),
                                  child: TextFormField(
                                    //textInputAction: widget.textInputAction,
                                    keyboardType: TextInputType.multiline,
                                    maxLines: 4,
                                    minLines: 1,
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
                                      hintText: getTrans(
                                          LangKey.WriteYourCommentHere),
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
                                    BlocProvider.of<PostBloc>(context).add(
                                        updateComment(context, editId,
                                            commentController.text));
                                    editId = 0;
                                    commentController.clear();
                                  } else {
                                    BlocProvider.of<PostBloc>(context).add(
                                      createComment(
                                        context,
                                        state.postDetails!.id ?? 0,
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
                      )
                    ],
                  ),
                  SizedBox(
                    height: 136,
                    child: Container(
                      color: AppColors.homeBackGround,
                      padding: EdgeInsets.only(bottom: 8),
                      child: Container(
                        padding: EdgeInsets.all(14),
                        margin: EdgeInsets.only(
                            left: 14, right: 14, bottom: 0, top: 40),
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
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                Navigator.pop(context);
                              },
                              child: SvgIcon(
                                isArabic
                                    ? SvgIcons.arrowRight
                                    : SvgIcons.arrowLeft,
                                alignment: Alignment.center,
                                size: 24,
                              ),
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                              ),
                              child: CircleAvatar(
                                radius: 30,
                                child: CachedNetworkImage(
                                  imageUrl: state.postDetails!.user!.avatar!,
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
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InkWell(
                                    onTap: () {
                                      Navigator.pushNamed(context, Routes.profile,
                                          arguments: ProfileArguments(
                                            userId: state.postDetails!.user!.id!,
                                          ));
                                    },
                                    child: Row(
                                      children: [
                                        // salek
                                        // if (LocalStorageService().loginType ==
                                        //     AppLoginType.Business)
                                        //   SvgIcon(
                                        //     SvgIcons.businessLogo,
                                        //     size: 24,
                                        //   ),
                                        if (LocalStorageService().loginType == AppLoginType.Business)
                                          UserTypeContainer(isBusiness: true,)
                                        else
                                          UserTypeContainer(isBusiness: false,),
                                        Expanded(
                                          child: Text(
                                            state.postDetails!.user!.name!,
                                            style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.blackColor),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Padding(
                                    padding: const EdgeInsets.only(left: 6),
                                    child: Text(state.postDetails!.created_since ?? "",
                                      // durationWord.getDurationWord(
                                      //     state.postDetails!.duration),
                                      //state.postDetails!.created_at.toString() + '1 Hour ago',
                                      style: TextStyle(
                                          fontSize: 10,
                                          color: AppColors.darkGrey),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Align(
                              alignment: Alignment.topLeft,
                              child: InkWell(
                                onTap: () {
                                  if (currentUser.id ==
                                      state.postDetails!.user!.id) {
                                    optionsMyPost(context, state);
                                  } else
                                    optionsPuplic(context, currentUser,
                                        state.postDetails!, MediaTypes.post,false);
                                },
                                child: SvgIcon(
                                  SvgIcons.options,
                                  size: 24,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                ],
              ),
            );
          }
        },
      ),
    );
  }

  Container postPhotos(PostState state) {
    if (state.postDetails!.attachments!.length == 0)
      return Container();
    else
      return Container(
        height: state.postDetails!.attachments![selectedPage].height ?? 0,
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
                    imageList: state.postDetails!.attachments!,
                    selected: index,
                  ),
                );
              },
              child: Container(
                //width: 250,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                ),
                child: state.postDetails!.attachments!.length > 0
                    ? Stack(
                        fit: StackFit.expand,
                        children: [
                          state.postDetails!.attachments![index].type == "VIDEO"
                              ? VideoShowWidget(
                                  attachment:
                                      state.postDetails!.attachments![index],
                                  isPaused: true,
                                )
                              : CachedNetworkImage(
                                  progressIndicatorBuilder:
                                      (context, url, progress) =>
                                          NetworkImageLoading(),
                                  errorWidget: (context, url, error) =>
                                      Container(),
                                  fit: BoxFit.contain,
                                  imageUrl: state.postDetails!
                                              .attachments![index].type ==
                                          "VIDEO"
                                      ? state.postDetails!.attachments![index]
                                              .preview ??
                                          ''
                                      : state.postDetails!.attachments![index]
                                              .asset ??
                                          ''),
                        ],
                      )
                    : Container(),
              ),
            );
          },
          itemCount: state.postDetails!.attachments!.length,
        ),
      );
  }

  ListView commentsList(PostState state, String getTrans(dynamic key)) {

    if(state.postCommentsPagination?.next_page==null){
      postCommentsTimer = false;
    }
    return ListView.separated(
      padding:  EdgeInsets.all(16),
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                ),
                child: CircleAvatar(
                  radius: 30,
                  child: CachedNetworkImage(
                    imageUrl: state.postComments![index].user!.avatar!,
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                Routes.profile,
                                arguments: ProfileArguments(
                                  userId: state.postComments![index].user!.id!,
                                ),
                              );
                            },
                            child: Text(
                              state.postComments![index].user!.name!,
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w700),
                            ),
                          ),
                          Text(
                            state.postComments![index].comment ?? '',
                            style:
                                TextStyle(fontSize: 12, color: AppColors.Grey),
                          ),
                        ],
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          durationWord.getDurationWord(
                              state.postComments![index].duration),
                          style: TextStyle(
                            color: AppColors.Grey,
                            fontSize: 12,
                          ),
                        ),
                        Spacer(),
                        if (currentUser.id !=
                            state.postComments![index].user!.id)
                          InkWell(
                            onTap: () {
                              if (state.postComments![index].liked ?? false) {
                                BlocProvider.of<PostBloc>(context).add(
                                    unlikeComment(context,
                                        state.postComments![index].id ?? 0));
                              } else {
                                BlocProvider.of<PostBloc>(context).add(
                                    likeComment(context,
                                        state.postComments![index].id ?? 0));
                              }
                            },
                            child: Row(
                              children: [
                                SvgIcon(
                                  state.postComments![index].liked ?? false
                                      ? SvgIcons.liked
                                      : SvgIcons.like,
                                  size: 34,
                                ),
                                SizedBox(
                                  width: 5,
                                ),
                                Text(
                                  state.postComments![index].liked ?? false
                                      ? getTrans(LangKey.liked)
                                      : getTrans(LangKey.like),
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: state.postComments![index].liked ??
                                              false
                                          ? AppColors.font
                                          : AppColors.Grey),
                                )
                              ],
                            ),
                          ),
                        if (currentUser.id ==
                            state.postComments![index].user!.id)
                          Row(
                            children: [
                              InkWell(
                                onTap: () {
                                  commentController.text =
                                      state.postComments![index].comment ?? '';
                                  editId = state.postComments![index].id ?? 0;
                                  maimListController.animateTo(
                                      maimListController
                                          .position.maxScrollExtent,
                                      duration: Duration(milliseconds: 1000),
                                      curve: Curves.easeInOut);
                                },
                                child: Text(
                                  getTrans(LangKey.Edit),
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
                                        title: getLang(context1,
                                            LangKey.areYouSureToDelete),
                                        textInButton:
                                            getLang(context1, LangKey.yes),
                                        textInButton2:
                                            getLang(context1, LangKey.no),
                                        callback: () {
                                          Navigator.pop(context1);

                                          BlocProvider.of<PostBloc>(context)
                                              .add(removeComment(
                                                  context,
                                                  state.postComments![index]
                                                          .id ??
                                                      0));
                                        },
                                        callback2: () {
                                          Navigator.pop(context1);
                                        },
                                        icon: Icons.info,
                                      );
                                    },
                                  );
                                },
                                child: Text(
                                  getTrans(LangKey.Delete),
                                  style: TextStyle(
                                    color: AppColors.redColor,
                                    fontSize: 12,
                                  ),
                                ),
                              )
                            ],
                          ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) {
        return SizedBox(
          height: 0,
        );
      },
      itemCount: state.postComments!.length,
    );
  }

  Future<dynamic> optionsMyPost(BuildContext context, PostState state) {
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

                      UpdatePost(context, state);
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
                              BlocProvider.of<PostBloc>(context).add(
                                removePost(context, state.postDetails!.id!),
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

  Future<dynamic> UpdatePost(BuildContext context, PostState state) {
    /*
    setState(() {
      state.AtSignUsersListHeight = 0;
      state.AtSignUsersListTopPostion = 148;
    });
    */

    TextEditingController? PostContentController =
        new TextEditingController(text: state.postDetails!.content);
    context.read<PostBloc>().add(SetAtSignUsersList(0, 148));
    context.read<PostBloc>().add(SetCurrentKey(""));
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
          value: _bloc,
          child: BlocBuilder<PostBloc, PostState>(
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
                            context, getLang(context, LangKey.UpdatePost)),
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
                        BlocBuilder<PostBloc, PostState>(
                          builder: (context, state1) {
                            return CustomTextFormField(
                              type: 3,
                              controller: PostContentController,
                              labelText: "",
                              maxLines: null,
                              validatorFun: (p0) {
                                return "";
                              },
                              onDetectionTypedFun: (p0) {
                                print(p0);
                                state.currentKey = p0!;
                                //context.read<HomeBlocs>().add(SetCurrentKey(p0!));
                                print(state.currentKey);
                                if (p0.contains('@') &&
                                    state.AtSignUsersListHeight == 0) {
                                  //setState(() {
                                  state.AtSignUsersListHeight = 150;
                                  state.AtSignUsersListTopPostion = 0;
                                  //context.read<HomeBlocs>().add(SetAtSignUsersList(150, 0));
                                  //});
                                }
                                if (p0.contains('@')) {
                                  state.FilteredUsersList = state.usersList!
                                      .where((element) => element
                                          .toLowerCase()
                                          .contains(state.currentKey
                                              .toLowerCase()
                                              .replaceAll('@', '')
                                              .replaceAll(' ', '')))
                                      .toList();

                                  if (state.FilteredUsersList!.length == 0) {
                                    state.AtSignUsersListHeight = 0;
                                    state.AtSignUsersListTopPostion = 148;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                  } else if (state.FilteredUsersList!.length ==
                                      1) {
                                    state.AtSignUsersListHeight = 40;
                                    state.AtSignUsersListTopPostion = 108;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(40, 108));
                                  } else if (state.FilteredUsersList!.length ==
                                      2) {
                                    state.AtSignUsersListHeight = 78;
                                    state.AtSignUsersListTopPostion = 70;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(78, 70));
                                  } else if (state.FilteredUsersList!.length ==
                                      3) {
                                    state.AtSignUsersListHeight = 115;
                                    state.AtSignUsersListTopPostion = 33;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(115, 33));
                                  } else {
                                    state.AtSignUsersListHeight = 148;
                                    state.AtSignUsersListTopPostion = 0;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(148, 0));
                                  }

                                  //setState(() {});
                                }
                                //context.read<HomeBlocs>().add(Emit());
                                return "";
                              },
                              onDetectionFinishedFun: () {
                                print("Finished");

                                //setState(() {
                                state.AtSignUsersListHeight = 0;
                                state.AtSignUsersListTopPostion = 148;
                                //});

                                //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                context.read<PostBloc>().add(Emit());
                              },
                            );
                          },
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        BlocBuilder<PostBloc, PostState>(
                          builder: (context, state1) {
                            return CustomeElevatedButton(
                                text: getLang(context, LangKey.UpdatePost),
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
                                  String caption = PostContentController.text;
                                  List<TagModel> Tags =
                                      Tag.GetTagsFromCaption(caption);
                                  BlocProvider.of<PostBloc>(context).add(
                                    UpdatePostEvent(context,
                                        state1.postDetails!.id!, caption, Tags),
                                  );
                                });
                          },
                        ),
                      ],
                    ),
                  ),
                  BlocBuilder<PostBloc, PostState>(
                    builder: (context, state1) {
                      return Positioned(
                        top: 0,
                        width: MediaQuery.of(context).size.width,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 250),
                          margin: EdgeInsets.only(
                            right: 60,
                            left: 60,
                            top: state.AtSignUsersListTopPostion,
                          ),
                          height: state.AtSignUsersListHeight,
                          decoration: BoxDecoration(
                              color: AppColors.whiteColor,
                              border: Border.all(color: AppColors.lightGrey),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(8),
                                topRight: Radius.circular(8),
                              )),
                          child: ListView.separated(
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.only(top: 5),
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  PostContentController
                                      .text = PostContentController.text
                                          .replaceAll(state.currentKey,
                                              " @${state.FilteredUsersList![index]} ")
                                          .trim() +
                                      " ";
                                  PostContentController.selection =
                                      TextSelection.fromPosition(TextPosition(
                                          offset: PostContentController
                                              .text.length));
                                  state.AtSignUsersListHeight = 0;
                                  state.AtSignUsersListTopPostion = 148;
                                  state.currentKey = "";
                                  //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                  //context.read<HomeBlocs>().add(SetCurrentKey(""));
                                  //setState(() {});
                                  context.read<PostBloc>().add(Emit());
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    state.FilteredUsersList![index],
                                    style: TextStyle(
                                      color: AppColors.blackColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (context, index) {
                              return Divider(
                                height: 3,
                              );
                            },
                            itemCount: state.FilteredUsersList == null
                                ? 0
                                : state.FilteredUsersList!.length,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
