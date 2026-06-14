import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/Share.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_blocs.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_events.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_states.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_bloc.dart';
import 'package:hashi/ui/Widgets/FeedPublic.dart';
import 'package:hashi/ui/Widgets/InteractiveList/InteractiveList.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/OptionsPublic.dart';
import 'package:hashi/ui/Widgets/customLoading.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customAddStory.dart';
import 'package:hashi/ui/Widgets/customPost.dart';
import 'package:hashi/ui/Widgets/customReel.dart';
import 'package:hashi/ui/Widgets/customStory.dart';
import 'package:hashi/ui/Widgets/custon_dialog_box.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../Widgets/customAddStoryNew.dart';
import '../MainPage/MainPage.dart';

class Home extends StatefulWidget {
  const Home({super.key});

  @override
  State<Home> createState() => _HomeState();
}

class _HomeState extends State<Home> {
  TextEditingController PostContentController =
      new TextEditingController(text: "");

  final AddPostBloc _bloc = AddPostBloc();
  late final HomeBlocs _bloc1 = HomeBlocs();
  //ScrollController MainScroll = new ScrollController();

  @override
  void dispose() {
    PostContentController.dispose();
    _bloc.close();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();

    // salek statusBar color
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      // statusBarColor: AppColors.appBarColorDark,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  @override
  Widget build(BuildContext context) {
    bool isArabic = LocalStorageService().language == 'ar';
    double mdw = MediaQuery.of(context).size.width;
    return SafeArea(
      child: Scaffold(
          appBar: appBarWidget(context),
          backgroundColor: AppColors.homeBackGround,
          //bottomNavigationBar: bottomNavigationBarWidget(),
          body: BlocProvider.value(
            value: _bloc1
              ..add(GetStoriesFeed(context, 1))
              ..add(GetSponsoredContent(context, 1))
              ..add(GetReelsFeed(context, 1))
              ..add(GetPostsFeed(context, 1)),
            child: BlocBuilder<HomeBlocs, HomeStates>(
              builder: (context, state) {
                return bodyWidget(state, context, isArabic, mdw);
              },
            ),
          )),
    );
  }

  AppBar appBarWidget(BuildContext context) {
    return AppBar(
      clipBehavior: Clip.hardEdge,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(10),
        ),
      ),
      actions: [
        Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 14),
            padding: EdgeInsets.only(left: 14),
            decoration: BoxDecoration(
              color: AppColors.whiteColor,
              borderRadius: BorderRadius.only(
                bottomRight: Radius.circular(10),
                bottomLeft: Radius.circular(10),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                    onTap: () {
                      MainScroll.animateTo(0,
                          duration: Duration(milliseconds: 800),
                          curve: Curves.easeInOut);
                    },
                    child: SizedBox(
                        height: 50, width: 80, child: Image.asset(Assets.newHomeLogo,))),
                Spacer(),
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.search);
                  },
                  child: Container(
                    margin: EdgeInsets.symmetric(horizontal: 14),
                    child: SvgIcon(
                      SvgIcons.search,
                      size: 20,
                    ),
                  ),
                ),
              ],
            ),
          ),
        )
      ],
    );
  }

  Column newsFeedIsEmptyWidget(bool isArabic, HomeStates state) {
    return Column(
      children: [
        Container(
          margin: EdgeInsets.all(14),
          width: double.infinity,
          height: 400,
          decoration: BoxDecoration(
            color: AppColors.homeBackGround,
            borderRadius: BorderRadius.circular(10),
          ),
          child: InkWell(
            onTap: () {
              context.read<HomeBlocs>().add(SetNewsFeedIsEmpty(false));
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                    width: 180, child: Image.asset(Assets.newsFeedIsEmpty)),
                Text(
                  getLang(context, LangKey.NewsFeedIsEmpty),
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
                ),
                Text(
                  getLang(
                      context, LangKey.ThereIsNoDataOnThisListTryAgainLater),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w400,
                      color: AppColors.lightGrey),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

/*
  Stack somethingWrongWidget(bool isArabic, HomeStates state) {
    return Stack(
      children: [
        Column(
          children: [
            Container(
              margin: EdgeInsets.only(top: 14),
              padding: isArabic
                  ? EdgeInsets.only(right: 14)
                  : EdgeInsets.only(left: 14),
              height: 83,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            return Padding(
                              padding: isArabic
                                  ? EdgeInsets.only(top: 1, right: 1)
                                  : EdgeInsets.only(top: 1, left: 1),
                              child: InkWell(
                                  onTap: () {
                                    createStory(context, state);
                                  },
                                  child: CustomAddStory()),
                            );
                          } else {
                            return Container(
                              margin: EdgeInsets.only(bottom: 17),
                              child: CircleAvatar(
                                radius: 32,
                                backgroundColor:
                                    AppColors.Grey.withOpacity(0.5),
                              ),
                            );
                          }
                        },
                        separatorBuilder: (context, index) {
                          return SizedBox(
                            width: 14,
                          );
                        },
                        itemCount: 7),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Container(
                margin: EdgeInsets.all(14),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: AppColors.whiteColor,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                        width: 180, child: Image.asset(Assets.somethingWrong)),
                    Text(
                      getLang(context, LangKey.SomethingWentWrong),
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Text(
                      getLang(context, LangKey.CheckYourInternetConnection),
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w400,
                        color: AppColors.lightGrey,
                      ),
                    ),
                    SizedBox(
                      height: 30,
                    ),
                    Container(
                      width: double.infinity,
                      padding: EdgeInsets.symmetric(horizontal: 40),
                      child: CustomeElevatedButton(
                        type: 1,
                        text: getLang(context, LangKey.Refresh),
                        color: AppColors.font,
                        onPressedFun: () {
                          context
                              .read<HomeBlocs>()
                              .add(SetSomethingWrong(false));
                        },
                      ),
                    )
                  ],
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
*/
  NotificationListener bodyWidget(
      HomeStates state, BuildContext context, bool isArabic, double mdw) {
    return NotificationListener(
      onNotification: (notification) {
        if (notification is ScrollStartNotification) {
          if (state.PostsPagination != null &&
              state.PostsPagination!.next_page != null &&
              state.PostState != StateEnum.start &&
              state.ReelState != StateEnum.start) {
            final maxScroll = MainScroll.position.maxScrollExtent;
            final currentScroll = MainScroll.offset;
            if (currentScroll >= maxScroll - (maxScroll / 20)) {
              state.PostState = StateEnum.start;
              if ((state.PostsPagination!.next_page ?? 0) % 2 != 0) {
                state.ReelState = StateEnum.start;
                // state.SponsoredContentState = StateEnum.start;
                // _bloc1.add(GetSponsoredContent(context, 0));
                _bloc1.add(GetReelsFeed(context, 0));
              }
              _bloc1.add(
                  GetPostsFeed(context, state.PostsPagination!.next_page ?? 0));
            }
          }
        }
        return true;
      },
      child: RefreshIndicator(
        onRefresh: () async {
          state.StoryState = StateEnum.start;
          state.ReelState = StateEnum.start;
          state.PostState = StateEnum.start;
          state.SponsoredContentState = StateEnum.start;
          BlocProvider.of<HomeBlocs>(context).add(GetStoriesFeed(context, 1));
          BlocProvider.of<HomeBlocs>(context)
              .add(GetSponsoredContent(context, 1));
          BlocProvider.of<HomeBlocs>(context).add(GetReelsFeed(context, 1));
          BlocProvider.of<HomeBlocs>(context).add(GetPostsFeed(context, 1));
        },
        color: AppColors.font,
        child: ListView(
          controller: MainScroll,
          //physics: BouncingScrollPhysics(),
          padding: isArabic
              ? EdgeInsets.only(right: 0, top: 10)
              : EdgeInsets.only(left: 0, top: 10),
          children: [
            // salek stories edited
            state.StoryState == StateEnum.loading
                ? Container(
                    margin: EdgeInsets.only(top: 0),
                    padding: isArabic
                        ? EdgeInsets.only(right: 14)
                        : EdgeInsets.only(left: 14),
                    height: 83,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                if (index == 0) {
                                  return Padding(
                                    padding: isArabic
                                        ? EdgeInsets.only(top: 1, right: 20)
                                        : EdgeInsets.only(top: 1, left: 20),
                                    child: InkWell(
                                        onTap: () {
                                          if (currentUser.type != AppLoginType.Business)
                                            return;
                                          createStory(context, state);
                                        },
                                        child: CustomAddStoryNew()),
                                  );
                                } else {
                                  return Container(
                                    margin: EdgeInsets.only(bottom: 17),
                                    width: mdw - 87,
                                    child: StoryLoading(),
                                  );
                                }
                              },
                              separatorBuilder: (context, index) {
                                return SizedBox(
                                  width: 11,
                                );
                              },
                              itemCount: 2),
                        ),
                      ],
                    ),
                  )

                : state.Stories.length > 0
                    ? Container(
                        padding: EdgeInsets.symmetric(horizontal: 14),
                        height: 83,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: ListView.separated(
                                clipBehavior: Clip.none,
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (context, index) {
                                  if (index == 0) {
                                    if(state.Stories.any((user) => user.id == currentUser.id))
                                        return Container();
                                    else
                                      return Row(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          InkWell(
                                            onTap: () {
                                              if (currentUser.type != AppLoginType.Business)
                                                return;
                                              createStory(context, state);
                                            },
                                            child: Padding(
                                              padding: isArabic
                                                  ? EdgeInsets.only(top: 1, right: 20)
                                                  : EdgeInsets.only(top: 1, left: 20),
                                              child: InkWell(
                                                  overlayColor: MaterialStateProperty.all(
                                                      AppColors.transparent),
                                                  onTap: () {
                                                    if (currentUser.type != AppLoginType.Business)
                                                      return;
                                                    createStory(context, state);
                                                  },
                                                  child: CustomAddStoryNew()),
                                            ),
                                          ),
                                        ],
                                      );
                                  } else {
                                    return Padding(
                                      padding: isArabic
                                          ? EdgeInsets.only(top: 1, right: 1)
                                          : EdgeInsets.only(top: 1, left: 1),
                                      child: InkWell(
                                        onTap: () {
                                          Navigator.pushNamed(
                                            context,
                                            Routes.storyDetails,
                                            arguments: FileArguments(
                                              pickedFile: null,
                                              Info: null,
                                              userId:
                                                  state.Stories[index - 1].id,
                                              users: state.Stories,
                                              currentIndex: index - 1,
                                            ),
                                          );
                                        },
                                        child: Stack(
                                          children: [
                                            CustomStory(
                                              removeAddIcon: false,
                                              isProfile:false,
                                              onTapIcon: () {
                                                if (currentUser.type != AppLoginType.Business)
                                                  return;
                                                createStory(context, state);
                                              } ,
                                              user: state.Stories[index - 1],
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }
                                },
                                separatorBuilder: (context, index) {
                                  return SizedBox(
                                    width: 14,
                                  );
                                },
                                itemCount: state.Stories.length + 1,
                              ),
                            ),
                          ],
                        ),
                      )
                    :
    LocalStorageService().loadUserModel()?.type == AppLoginType.Business ?
            Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          InkWell(
                            onTap: () {
                              if (currentUser.type != AppLoginType.Business)
                                return;
                              createStory(context, state);
                            },
                            child: Padding(
                              padding: isArabic
                                  ? EdgeInsets.only(top: 1, right: 20)
                                  : EdgeInsets.only(top: 1, left: 20),
                              child: InkWell(
                                  overlayColor: MaterialStateProperty.all(
                                      AppColors.transparent),
                                  onTap: () {
                                    if (currentUser.type != AppLoginType.Business)
                                      return;
                                    createStory(context, state);
                                  },
                                  child: CustomAddStoryNew()),
                            ),
                          ),
                        ],
                      ) : Container(),

            // : Container(
                //     padding: EdgeInsets.symmetric(horizontal: 14),
                //     height: 83,
                //     child: Row(
                //       crossAxisAlignment: CrossAxisAlignment.start,
                //       children: [
                //         Expanded(
                //           child: ListView.separated(
                //             clipBehavior: Clip.none,
                //             scrollDirection: Axis.horizontal,
                //             itemBuilder: (context, index) {
                //               if (index == 0) {
                //                 return Container();
                //                 // return Padding(
                //                 //   padding: isArabic
                //                 //       ? EdgeInsets.only(top: 1, right: 1)
                //                 //       : EdgeInsets.only(top: 1, left: 1),
                //                 //   child: InkWell(
                //                 //       overlayColor: MaterialStateProperty.all(
                //                 //           AppColors.transparent),
                //                 //       onTap: () {
                //                 //         createStory(context, state);
                //                 //       },
                //                 //       child: CustomAddStory(
                //                 //         isNew: true,
                //                 //       )),
                //                 // );
                //               } else {
                //                 return Padding(
                //                   padding: isArabic
                //                       ? EdgeInsets.only(top: 1, right: 1)
                //                       : EdgeInsets.only(top: 1, left: 1),
                //                   child: InkWell(
                //                     onTap: () {
                //                       Navigator.pushNamed(
                //                         context,
                //                         Routes.storyDetails,
                //                         arguments: FileArguments(
                //                           pickedFile: null,
                //                           Info: null,
                //                           userId: state.Stories[index - 1].id,
                //                           users: state.Stories,
                //                           currentIndex: index - 1,
                //                         ),
                //                       );
                //                     },
                //                     child: CustomStory(
                //                       user: state.Stories[index - 1],
                //                     ),
                //                   ),
                //                 );
                //               }
                //             },
                //             separatorBuilder: (context, index) {
                //               return SizedBox(
                //                 width: 14,
                //               );
                //             },
                //             itemCount: state.Stories.length + 1,
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
            SizedBox(
              height: 14,
            ),
            Visibility(
              visible: state.Posts.length == 0 &&
                  state.Reels.length == 0 &&
                  state.PostState != StateEnum.loading &&
                  state.ReelState != StateEnum.loading,
              child: newsFeedIsEmptyWidget(isArabic, state),
            ),
            Visibility(
                visible: state.Posts.length == 0 &&
                    state.PostState == StateEnum.loading,
                child: PostLoading(mdw)),
            if (state.Posts.length > 0 && state.PostState != StateEnum.loading)
              CustomPost(
                mdw: mdw,
                postContent: state.Posts[0],
                imageCount: 1,
                editPost: () {
                  Navigator.of(context).pop();
                  UpdatePost(context, state.Posts[0], state);
                },
                deletePost: () {
                  showDialog(
                    context: context,
                    builder: (context1) {
                      return CustomDialogBox(
                        check: false,
                        title: getLang(context1, LangKey.areYouSureToDelete),
                        textInButton: getLang(context1, LangKey.yes),
                        textInButton2: getLang(context1, LangKey.no),
                        callback: () {
                          Navigator.of(context1).pop();
                          Navigator.of(context).pop();
                          _bloc1.add(removePost(context, state.Posts[0].id!));
                        },
                        callback2: () {
                          Navigator.pop(context1);
                        },
                        icon: Icons.info,
                      );
                    },
                  );
                },
                OptionsPublic: () async {
                  bool followDetect = state.Posts[0].user!.following!;
                  await optionsPuplic(
                      context, currentUser, state.Posts[0], MediaTypes.post,true);
                  if (followDetect != state.Posts[0].user!.following!) {
                    _bloc1.add(EmitList(state.Posts[0].user!.id,
                        state.Posts[0].user!.following));
                  }
                },
                sharePost: () async {
                  await Shares().share(state.Posts[0].share_url!);
                },
                likesList: () {
                  if (state.Posts[0].likes_count! > 0) {
                    InteractiveList(context, currentUser, state.Posts[0],
                        MediaTypes.post, false);
                  }
                },
                MyProfile: currentUser.id == state.Posts[0].user?.id,
                currentUser: currentUser,
                likePost: () {
                  if (state.Posts[0].liked!) {
                    //unlike
                    _bloc1.add(unLikePost(context, state.Posts[0].id!));
                  } else {
                    //like
                    _bloc1.add(likePost(context, state.Posts[0].id!));
                  }
                },
              ),
            if (state.Posts.length > 0 && state.PostState != StateEnum.loading)
              SizedBox(
                height: 14,
              ),
            Visibility(
              visible: (state.SponsoredContent.length > 0) &&
                  state.PostState != StateEnum.loading &&
                  state.ReelState != StateEnum.loading &&
                  state.SponsoredContent != StateEnum.loading &&
                  (state.Posts.length > 0 || state.Reels.length > 0),
              child: InkWell(
                child: Container(
                  height: 180,
                  margin: EdgeInsets.symmetric(vertical: 14),
                  child: CachedNetworkImage(
                    imageUrl: (state.SponsoredContent.length > 0)
                        ? state.SponsoredContent[0].image ??
                            "" // if part of Flutter if else
                        : "",
                    fit: BoxFit.cover,
                    errorWidget: (context, url, error) {
                      return Container();
                    },
                  ),
                ),
                onTap: () async {
                  (state.SponsoredContent.length > 0);
                  final _url = Uri.parse(state.SponsoredContent[0].url ?? "");
                  if (!await launchUrl(_url,
                      mode: LaunchMode.externalApplication)) {
                    // <--
                    throw Exception('Could not launch $_url');
                  }
                },
              ),
            ),
            Visibility(
              visible: state.Reels.length > 0 &&
                  state.ReelState != StateEnum.loading,
              child: Container(
                padding: EdgeInsets.all(14),
                child: Text(
                  getLang(context, LangKey.Reels),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
            ),
            state.ReelState == StateEnum.loading
                ? ReelLoading()
                : Container(
              height: state.Reels.length == 0 ? 0 : 290,
              padding: EdgeInsets.only(bottom: 14),
              child: ListView.separated(
                padding: EdgeInsets.symmetric(horizontal: 14),
                clipBehavior: Clip.none,
                scrollDirection: Axis.horizontal,
                itemBuilder: (context, index) {
                  return Container(
                    height: 270,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: InkWell(
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          Routes.reelDetails,
                          arguments: ReelsArguments(
                            Reels: state.Reels,
                            ReelsPagination: state.ReelsPagination,
                            index: index,
                          ),
                        );
                      },
                      child: CustomReel(
                        reel: state.Reels[index],
                        playDuration: Duration(seconds: 5),
                      ),
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return SizedBox(
                    width: 14,
                  );
                },
                itemCount: state.Reels.length,
              ),
            ),
            Visibility(
              visible: state.PostState == StateEnum.loading,
              child: PostLoading(mdw),
            ),
            Visibility(
              visible: state.Posts.length > 0 &&
                  state.PostState != StateEnum.loading,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 0),
                child: ListView.separated(
                  physics: PageScrollPhysics(),
                  shrinkWrap: true,
                  itemCount: (state.PostsPagination != null &&
                          state.PostsPagination!.next_page != null)
                      ? state.Posts.length + 1
                      : state.Posts.length,
                  separatorBuilder: (context, index) {
                    return SizedBox(
                      height: 14,
                    );
                  },
                  itemBuilder: (context1, index) {
                    if (index == 0)
                      return SizedBox();
                    else if (state.Posts.length > 0 &&
                        index == state.Posts.length &&
                        state.NewPostState == StateEnum.loading &&
                        state.ReelState != StateEnum.loading)
                      return Center(
                        child: CircularProgressIndicator(
                          color: AppColors.font,
                        ),
                      );
                    else if (state.Posts.length > 0 &&
                        index == state.Posts.length &&
                        state.NewPostState == StateEnum.loading &&
                        state.ReelState == StateEnum.loading)
                      return SizedBox();
                    else if (index == state.Posts.length)
                      return Center(
                        child: InkWell(
                          onTap: () {
                            state.PostState = StateEnum.start;
                            if ((state.PostsPagination!.next_page ?? 0) % 2 !=
                                0) {
                              state.ReelState = StateEnum.start;
                              // state.SponsoredContentState = StateEnum.start;
                              // _bloc1.add(GetSponsoredContent(context, state.SponsoredContentPagination!.next_page ?? 0));
                              _bloc1.add(GetReelsFeed(context, 0));
                            }
                            _bloc1.add(GetPostsFeed(context,
                                state.PostsPagination!.next_page ?? 0));
                          },
                          child: Container(
                            padding: EdgeInsets.symmetric(
                                horizontal: 20, vertical: 7),
                            height: 35,
                            decoration: BoxDecoration(
                              boxShadow: [
                                BoxShadow(
                                  color: AppColors.blackColor.withOpacity(0.15),
                                  blurRadius: 2,
                                  spreadRadius: 1,
                                  offset: Offset(0, 2),
                                )
                              ],
                              color: AppColors.whiteColor,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "Load More",
                              style: TextStyle(
                                color: AppColors.Grey,
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ),
                      );
                    else if (state.Posts[index].id == -1) //show reel heare
                      return Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Visibility(
                            visible: (state.SponsoredContent.length > 1) &&
                                state.PostState != StateEnum.loading &&
                                state.ReelState != StateEnum.loading &&
                                state.SponsoredContent != StateEnum.loading,
                            child: InkWell(
                              child: Container(
                                height: 180,
                                width: double.infinity,
                                margin: EdgeInsets.symmetric(vertical: 14),
                                child: CachedNetworkImage(
                                  imageUrl: (state.SponsoredContent.length > 1)
                                      ? state
                                              .SponsoredContent[(state
                                                      .SponsoredContentPagination
                                                      ?.current_page) ??
                                                  0 - 1]
                                              .image ??
                                          "" // if part of Flutter if else
                                      : "",
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) {
                                    return Container();
                                  },
                                ),
                              ),
                              onTap: () async {
                                (state.SponsoredContent.length > 1);
                                final _url = Uri.parse(state
                                        .SponsoredContent[(state
                                                .SponsoredContentPagination
                                                ?.current_page) ??
                                            0 - 1]
                                        .url ??
                                    "");
                                if (!await launchUrl(_url,
                                    mode: LaunchMode.externalApplication)) {
                                  // <--
                                  throw Exception('Could not launch $_url');
                                }
                              },
                            ),
                          ),
                          Visibility(
                            visible: state.Reels.length > 0 &&
                                state.ReelState != StateEnum.loading,
                            child: Container(
                              padding: EdgeInsets.all(14),
                              child: Text(
                                getLang(context, LangKey.Reels),
                                style: TextStyle(
                                    fontSize: 16, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ),
                          state.ReelState == StateEnum.loading
                              ? SizedBox(
                                  child: Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.font,
                                    ),
                                  ),
                                )
                              : Container(
                                  height: 290,
                                  padding: EdgeInsets.only(bottom: 14),
                                  child: ListView.separated(
                                    padding:
                                        EdgeInsets.symmetric(horizontal: 14),
                                    clipBehavior: Clip.none,
                                    scrollDirection: Axis.horizontal,
                                    itemBuilder: (context, index) {
                                      return Container(
                                        height: 270,
                                        clipBehavior: Clip.hardEdge,
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(10),
                                        ),
                                        child: InkWell(
                                          onTap: () {
                                            Navigator.pushNamed(
                                              context,
                                              Routes.reelDetails,
                                              arguments: ReelsArguments(
                                                  Reels: state.Reels,
                                                  index: index),
                                            );
                                          },
                                          child: CustomReel(
                                              reel: state.Reels[index]),
                                        ),
                                      );
                                    },
                                    separatorBuilder: ((context, index) {
                                      return SizedBox(
                                        width: 14,
                                      );
                                    }),
                                    itemCount: state.Reels.length,
                                  ),
                                ),
                        ],
                      );
                    else
                      return CustomPost(
                        mdw: mdw,
                        postContent: state.Posts[index],
                        imageCount: 1,
                        editPost: () {
                          Navigator.of(context).pop();
                          UpdatePost(context, state.Posts[index], state);
                        },
                        sharePost: () async {
                          await Shares().share(state.Posts[index].share_url!);
                        },
                        deletePost: () {
                          showDialog(
                            context: context,
                            builder: (context1) {
                              return CustomDialogBox(
                                check: false,
                                title: getLang(
                                    context1, LangKey.areYouSureToDelete),
                                textInButton: getLang(context1, LangKey.yes),
                                textInButton2: getLang(context1, LangKey.no),
                                callback: () {
                                  Navigator.of(context1).pop();
                                  Navigator.of(context).pop();
                                  _bloc1.add(removePost(
                                      context, state.Posts[index].id!));
                                },
                                callback2: () {
                                  Navigator.pop(context1);
                                },
                                icon: Icons.info,
                              );
                            },
                          );
                        },
                        OptionsPublic: () async {
                          bool followDetect =
                              state.Posts[index].user!.following!;
                          await optionsPuplic(context, currentUser,
                              state.Posts[index], MediaTypes.post, true
                          );
                          if (followDetect !=
                              state.Posts[index].user!.following!) {
                            _bloc1.add(EmitList(state.Posts[index].user!.id,
                                state.Posts[index].user!.following));
                          }
                        },
                        likesList: () {
                          if (state.Posts[index].likes_count! > 0) {
                            InteractiveList(context1, currentUser,
                                state.Posts[index], MediaTypes.post, false);
                          }
                        },
                        MyProfile:
                            currentUser.id == state.Posts[index].user!.id,
                        currentUser: currentUser,
                        likePost: () {
                          if (state.Posts[index].liked!) {
                            //unlike
                            _bloc1.add(
                                unLikePost(context, state.Posts[index].id!));
                          } else {
                            //like
                            _bloc1.add(
                                likePost(context, state.Posts[index].id!));
                          }
                        },
                      );
                  },
                ),
              ),
            ),
            SizedBox(
              height: 120,
            )
          ],
        ),
      ),
    );
  }

  Future<dynamic> createStory(BuildContext context, HomeStates state) {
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
              //height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: ListView(
                shrinkWrap: true,
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.all(24),
                children: [
                  ButomModelSheetHeader(
                      context, getLang(context, LangKey.CreateStory)),
                  SizedBox(
                    height: 24,
                  ),
                  ListTile(
                    shape: Border(
                      bottom: BorderSide(
                        width: 1,
                        color: AppColors.lightGrey.withOpacity(0.3),
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      // FilePickerResult? result = await FilePicker.platform
                      //     .pickFiles(type: FileType.custom, allowedExtensions: [
                      //   "mp4",
                      //   "png",
                      //   "jpg",
                      //   "jpeg",
                      //   "3gp"
                      // ]);
                      XFile? result = await ImagePicker().pickMedia();
                      if (result != null) {
                        // state.ImageInfo = result.files.first;

                        // XFile? pickedFile = await _getXFile(result);
                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: result,
                              mediaType: MediaTypes.story),
                        );
                      }
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.collections_outlined,
                      color: AppColors.font,
                      size: 30,
                    ),
                    title: Text(
                      getLang(context, LangKey.FromGallery),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  ListTile(
                    shape: Border(
                      bottom: BorderSide(
                        width: 1,
                        color: AppColors.lightGrey.withOpacity(0.3),
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      state.pickedFile = await ImagePicker()
                          .pickVideo(source: ImageSource.camera);
                      if (state.pickedFile != null)
                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: state.pickedFile,
                              mediaType: MediaTypes.story),
                        );
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: SvgIcon(
                      SvgIcons.story,
                      size: 30,
                    ),
                    title: Text(
                      getLang(context, LangKey.CaptureVideo),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  ListTile(
                    onTap: () async {
                      Navigator.pop(context);
                      state.pickedFile = await ImagePicker()
                          .pickImage(source: ImageSource.camera);
                      if (state.pickedFile != null)
                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: state.pickedFile,
                              mediaType: MediaTypes.story),
                        );
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: SvgIcon(
                      SvgIcons.camera,
                      size: 30,
                    ),
                    title: Text(
                      getLang(context, LangKey.TakeAPhoto),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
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

  Future<dynamic> UpdatePost(
      BuildContext context, MediaModel currentPost, HomeStates state) {
    TextEditingController? PostContentController =
        new TextEditingController(text: currentPost.content);
    context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
    context.read<HomeBlocs>().add(SetCurrentKey(""));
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
          currentUser: currentUser,
          isAdd: false,
          bloc: _bloc,
          bloc1: _bloc1,
          PostContentController: PostContentController,
          currentMedia: currentPost,
        );
      },
    );
  }

  Future<XFile?> _getXFile(FilePickerResult? result) async {
    if (result != null) {
      final chosenFile = result.files.first;
      if (chosenFile.path != null) {
        // Android, iOS, Desktop
        return XFile(chosenFile.path!);
      } else {
        // Web
        return XFile.fromData(
          chosenFile.bytes!,
          name: chosenFile.name,
        );
      }
    }
    return null;
  }
}
