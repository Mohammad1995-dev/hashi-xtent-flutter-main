import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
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
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Home/Home.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_blocs.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_events.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_states.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_event.dart';
import 'package:hashi/ui/Pages/Notifications/Notifications.dart';
import 'package:hashi/ui/Pages/Profile/Profile.dart';
import 'package:hashi/ui/Pages/ReelDetails/ReelDetails.dart';
import 'package:hashi/ui/Widgets/FeedPublic.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:image_picker/image_picker.dart';

import 'bloc/add_post_bloc.dart';
import 'bloc/add_post_state.dart';

class MainPage extends StatefulWidget {
  const MainPage({super.key});

  @override
  State<MainPage> createState() => _MainPageState();
}

PageController? mainPageController;
int? selectedPage;
//int? selectedState;
late bool priventOnChange;
final AddPostBloc _bloc = AddPostBloc();
late GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
late UserModel currentUser;
List<Map<String, dynamic>>? imageList = [];
List<MentionModel> MentionsList = [];
bool delete = false;
bool start = false;
TextEditingController? PostContentController;
int textCurrentLength = 0;
ScrollController MainScroll = new ScrollController();

class _MainPageState extends State<MainPage> {
  ScrollController mentionListController = new ScrollController();
  @override
  void initState() {
    selectedPage = 0;
    //selectedState = 0;
    priventOnChange = false;
    mainPageController = new PageController(initialPage: selectedPage!);
    currentUser = LocalStorageService().loadUserModel()!;
    listKey = GlobalKey<AnimatedListState>();
    PostContentController = new TextEditingController(text: "");
    //mentionListController.addListener(_onScroll);
    super.initState();

    // salek statusBar color
    // SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    //   statusBarColor: AppColors.appBarColorDark,
    //   statusBarIconBrightness:
    //   Brightness.dark,
    // ));
  }

/*
  void _onScroll() {
    final maxScroll = mentionListController.position.maxScrollExtent;
    final currentScroll = mentionListController.offset;
    if (currentScroll >= maxScroll) {
      context.read<AddPostBloc>().add(GetMentionsList(context, 1, ''));
    }
  }
*/
  @override
  void dispose() {
    _bloc.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: onWillPop,
      child: Scaffold(
        body: Stack(
          fit: StackFit.expand,
          children: [
            PageView(
              physics: NeverScrollableScrollPhysics(),
              controller: mainPageController,
              children: [
                Home(),
                Notifications(),
                ReelDetails(arguments: ReelsArguments(Reels: null)),
                Profile(
                    arguments: ProfileArguments(
                        userId: currentUser.id!, fromMain: true))
              ],
              onPageChanged: (value) {
                if (!priventOnChange) {
                  selectedPage = value;
                  setState(() {});
                }
              },
            ),
            Positioned(
                left: 0.7,
                right: 0.7,
                bottom: 1.5,
                child: bottomNavigationBarWidget())
          ],
        ),
      ),
    );
  }

  Widget bottomNavigationBarWidget() {
    return Container(
      color: AppColors.whiteColor,
      width: MediaQuery.of(context).size.width,
      height: 75,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Row(
            // mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Expanded(
                child: InkWell(
                  onTap: () async {
                    selectedPage = 0;
                    priventOnChange = true;
                    await mainPageController?.animateToPage(0,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.ease);
                    MainScroll.animateTo(0,
                        duration: Duration(milliseconds: 800),
                        curve: Curves.easeInOut);
                    //size = 24;
                    //padding = 9.25;
                    priventOnChange = false;
                    setState(() {});
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgIcon(
                        selectedPage == 0
                            ? SvgIcons.homeColored
                            : SvgIcons.homeColored,
                        size: 24,
                      ),
                      Text(
                        getLang(context, LangKey.Home),
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedPage == 0
                              ? AppColors.blackColor
                              : AppColors.Grey,
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Expanded(
              child: InkWell(
                  onTap: () async {
                    selectedPage = 1;
                    priventOnChange = true;
                    await mainPageController?.animateToPage(1,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.ease);
                    priventOnChange = false;
                    setState(() {});
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgIcon(
                        selectedPage == 1
                            ? SvgIcons.notiColored
                            : SvgIcons.notiColored,
                        size: 24,
                      ),
                      Text(
                        getLang(context, LangKey.Notifications),
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedPage == 1
                              ? AppColors.blackColor
                              : AppColors.Grey,
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    createPostMain(context);
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgIcon(
                        selectedPage == 1
                            ? SvgIcons.addBottomNav
                            : SvgIcons.addBottomNav,
                        size: 40,
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    /*
                    selectedPage = 2;
                    priventOnChange = true;
                    await mainPageController?.animateToPage(2,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.ease);
                    priventOnChange = false;
                    setState(() {});
                    */
                    Navigator.pushNamed(context, Routes.reelDetails,
                        arguments: ReelsArguments(Reels: null));
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgIcon(
                        selectedPage == 2
                            ? SvgIcons.reelNavColored
                            : SvgIcons.reelNavColored,
                        size: 24,
                      ),
                      Text(
                        getLang(context, LangKey.Reels),
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedPage == 2
                              ? AppColors.blackColor
                              : AppColors.Grey,
                        ),
                      )
                    ],
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: () async {
                    selectedPage = 3;
                    priventOnChange = true;
                    await mainPageController?.animateToPage(3,
                        duration: Duration(milliseconds: 300),
                        curve: Curves.ease);
                    priventOnChange = false;
                    setState(() {});
                  },
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: CachedNetworkImage(
                          imageUrl: currentUser.avatar!,
                          height: 24,
                          width: 24,
                        ),
                      ),
                      /*SvgIcon(
                        selectedPage == 3
                            ? SvgIcons.profileColored
                            : SvgIcons.profile,
                        size: 24,
                      ),*/
                      Text(
                        getLang(context, LangKey.Profile),
                        style: TextStyle(
                          fontSize: 12,
                          color: selectedPage == 3
                              ? AppColors.blackColor
                              : AppColors.Grey,
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<dynamic> createPostMain(BuildContext context) {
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
          return BlocProvider(
            create: (context) =>
                AddPostBloc()..add(LoadUserData(context, currentUser.id!)),
            child: BlocBuilder<AddPostBloc, AddPostState>(
              builder: (context, state1) {
                if (state1.UserState == StateEnum.loading) {
                  return SizedBox(
                    height: 120,
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.font,
                      ),
                    ),
                  );
                } else {
                  currentUser = state1.user ?? currentUser;
                  return BlocBuilder<HomeBlocs, HomeStates>(
                    builder: (context, state) {
                      return Container(
                        clipBehavior: Clip.hardEdge,
                        padding: EdgeInsets.symmetric(horizontal: 5),
                        //height: 240,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.horizontal(
                              left: Radius.circular(3),
                              right: Radius.circular(3)),
                        ),
                        child: ListView(
                          shrinkWrap: true,
                          physics: BouncingScrollPhysics(),
                          padding: EdgeInsets.all(24),
                          children: [
                            ButomModelSheetHeader(
                                context, getLang(context, LangKey.StartPost)),
                            SizedBox(
                              height: 24,
                            ),
                            Row(
                              children: [
                                Container(
                                  clipBehavior: Clip.hardEdge,
                                  decoration: BoxDecoration(
                                      borderRadius:
                                          BorderRadius.circular(27.5)),
                                  child: CircleAvatar(
                                      backgroundColor: AppColors.lightGrey1,
                                      radius: 27.5,
                                      child: CachedNetworkImage(
                                        imageUrl: currentUser.avatar!,
                                      )
                                      // Image.asset(Assets.company),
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
                            if (state1.user!.type == AppLoginType.Personal)
                              Container(
                                padding: EdgeInsets.all(14),
                                margin: EdgeInsets.only(top: 14),
                                decoration: BoxDecoration(
                                  color: AppColors.font.withOpacity(0.05),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceEvenly,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SvgIcon(
                                      SvgIcons.infoColored,
                                      size: 24,
                                    ),
                                    SizedBox(
                                      width: 10,
                                    ),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            getLang(context, LangKey.Important),
                                            style: TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w700),
                                          ),
                                          Text(
                                            getLang(
                                                context,
                                                LangKey
                                                    .YoureAllowedToAdd3posts),
                                            style: TextStyle(
                                                fontSize: 14,
                                                color: AppColors.Grey,
                                                fontWeight: FontWeight.w300),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            SizedBox(
                              height: 14,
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
                                createPost(context, true, state);
                              },
                              contentPadding: EdgeInsets.zero,
                              leading: SvgIcon(
                                SvgIcons.post,
                                size: 30,
                              ),
                              title: Text(
                                getLang(context, LangKey.CreatePost),
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (state1.user!.type != AppLoginType.Personal)
                              ListTile(
                              shape: Border(
                                bottom: LocalStorageService().loginType ==
                                        AppLoginType.Business
                                    ? BorderSide(
                                        width: 1,
                                        color: AppColors.lightGrey
                                            .withOpacity(0.3),
                                      )
                                    : BorderSide.none,
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                createReel(context, state);
                              },
                              contentPadding: EdgeInsets.zero,
                              leading: SvgIcon(
                                SvgIcons.reel,
                                size: 30,
                              ),
                              title: Text(
                                getLang(context, LangKey.CreateReel),
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                            if (currentUser.type == AppLoginType.Business)
                            ListTile(
                              onTap: () async {
                                Navigator.pop(context);
                                createStory(context, state);
                              },
                              contentPadding: EdgeInsets.zero,
                              leading: SvgIcon(
                                SvgIcons.story,
                                size: 30,
                              ),
                              title: Text(
                                getLang(context, LangKey.CreateStory),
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
                }
              },
            ),
          );
        });
      },
    );
  }

  Future<dynamic> createPost(
      BuildContext context, bool isAdd, HomeStates state) {
    PostContentController = new TextEditingController(text: "");
    textCurrentLength = 0;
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
          isAdd: isAdd,
          bloc: _bloc,
          PostContentController: PostContentController!,
        );
      },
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
      builder: (context) {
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
                      //Navigator.pop(context);
                      XFile? result = await ImagePicker().pickMedia();
                      /*
                      FilePickerResult? result = await FilePicker.platform
                          .pickFiles(type: FileType.custom, allowedExtensions: [
                        "mp4",
                        "png",
                        "jpg",
                        "jpeg",
                        "3gp"
                      ]);
                      */
                      //XFile? pickedFile = await _getXFile(result);
                      if (result != null) {
                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: result, mediaType: MediaTypes.story),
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
                      //Navigator.pop(context);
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
                      //Navigator.pop(context);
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

  Future<dynamic> createReel(BuildContext context, HomeStates state) {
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
            padding: EdgeInsets.all(24),
            children: [
              ButomModelSheetHeader(
                  context, getLang(context, LangKey.CreateReel)),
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
                  //Navigator.pop(context);
                  state.pickedFile =
                      await state.picker.pickVideo(source: ImageSource.gallery);
                  if (state.pickedFile != null)
                    Navigator.pushNamed(
                      context,
                      Routes.createStory,
                      arguments: FileArguments(
                          pickedFile: state.pickedFile,
                          mediaType: MediaTypes.reel),
                    );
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
                onTap: () async {
                  //Navigator.pop(context);
                  state.pickedFile =
                      await ImagePicker().pickVideo(source: ImageSource.camera);
                  if (state.pickedFile != null)
                    Navigator.pushNamed(
                      context,
                      Routes.createStory,
                      arguments: FileArguments(
                          pickedFile: state.pickedFile,
                          mediaType: MediaTypes.reel),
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
            ],
          ),
        );
      },
    );
  }

  DateTime? currentBackPressTime;
  Future<bool> onWillPop() {
    if (selectedPage != 0) {
      selectedPage = 0;
      mainPageController?.animateToPage(0,
          duration: Duration(milliseconds: 300), curve: Curves.ease);
      setState(() {});
      return Future.value(false);
    }
    DateTime now = DateTime.now();
    if (currentBackPressTime == null ||
        now.difference(currentBackPressTime!) > Duration(seconds: 2)) {
      currentBackPressTime = now;
      Fluttertoast.showToast(msg: getLang(context, LangKey.ClickAgainToExit));
      return Future.value(false);
    }
    return Future.value(true);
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

/*
  Future<dynamic> createPost(
      BuildContext context, bool isAdd, HomeStates state) {
    PostContentController = new TextEditingController(text: "");
    textCurrentLength = 0;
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
        return BlocProvider.value(
          value: _bloc,
          child: BlocProvider(
            create: (context) => AddPostBloc(),
            child: BlocBuilder<HomeBlocs, HomeStates>(
              builder: (context, state) {
                return BlocListener<AddPostBloc, AddPostState>(
                  listener: (context, state1) {
                    if (state1.mentionsList.length == 0) {
                      state.AtSignUsersListHeight = 0;
                      state.AtSignUsersListTopPostion = 148;
                    } else if (state1.mentionsList.length == 1) {
                      state.AtSignUsersListHeight = 40;
                      state.AtSignUsersListTopPostion = 108;
                    } else if (state1.mentionsList.length == 2) {
                      state.AtSignUsersListHeight = 78;
                      state.AtSignUsersListTopPostion = 70;
                    } else if (state1.mentionsList.length == 3) {
                      state.AtSignUsersListHeight = 115;
                      state.AtSignUsersListTopPostion = 33;
                    } else {
                      state.AtSignUsersListHeight = 148;
                      state.AtSignUsersListTopPostion = 0;
                    }
                  },
                  child: BlocBuilder<AddPostBloc, AddPostState>(
                    builder: (context, state1) {
                      ClearPhotoList(state1);
                      /*
                      mentionListController.addListener(
                        () {
                          final maxScroll =
                              mentionListController.position.maxScrollExtent;
                          final currentScroll = mentionListController.offset;
                          if (currentScroll >= maxScroll) {
                            context.read<AddPostBloc>().add(
                                  GetMentionsList(
                                    context,
                                    state1.mentionsListPagination!.next_page!,
                                    state.currentKey,
                                  ),
                                );
                          }
                        },
                      );
                      */
                      return StatefulBuilder(
                        builder: (BuildContext context1, StateSetter setState) {
                          return Stack(
                            clipBehavior: Clip.hardEdge,
                            children: [
                              Container(
                                clipBehavior: Clip.hardEdge,
                                padding: EdgeInsets.only(
                                  right: 5,
                                  left: 5,
                                  bottom:
                                      MediaQuery.of(context).viewInsets.bottom,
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
                                        context,
                                        isAdd
                                            ? getLang(
                                                context, LangKey.StartPost)
                                            : getLang(
                                                context, LangKey.UpdatePost)),
                                    SizedBox(
                                      height: 24,
                                    ),
                                    Row(
                                      children: [
                                        Container(
                                          clipBehavior: Clip.hardEdge,
                                          decoration: BoxDecoration(
                                              borderRadius:
                                                  BorderRadius.circular(27.5)),
                                          child: CircleAvatar(
                                              backgroundColor:
                                                  AppColors.lightGrey1,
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
                                      height: 15,
                                    ),
                                    PostContentInput(state, context),
                                    Visibility(
                                      visible: isAdd,
                                      child: postPhotoes(context),
                                    ),
                                    PublishButton(context, isAdd, state1),
                                  ],
                                ),
                              ),
                              Positioned(
                                top: 0,
                                width: MediaQuery.of(context).size.width,
                                child:
                                    mentionListWidget(context, state, state1),
                              ),
                            ],
                          );
                        },
                      );
                    },
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
*/

/*
  Container postPhotoes(BuildContext context) {
    return Container(
      height: 50,
      margin: EdgeInsets.only(top: 14, bottom: 24),
      child: Row(
        textDirection: TextDirection.rtl,
        children: [
          InkWell(
            onTap: () async {
              addPhotoBottomSheet(context);
            },
            child: DottedBorder(
              borderType: BorderType.RRect,
              color: AppColors.font,
              padding: EdgeInsets.zero,
              radius: Radius.circular(5),
              strokeWidth: 2,
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                    color: AppColors.font.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppColors.whiteColor)),
                child: Center(
                  child: SvgIcon(
                    SvgIcons.addRoundedFilled,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 1,
          ),
          BlocBuilder<AddPostBloc, AddPostState>(builder: (context, state) {
            return Expanded(
              child: AnimatedList(
                  key: listKey,
                  reverse: true,
                  physics: BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  initialItemCount: imageList!.length,
                  itemBuilder: (context1, index, animation) {
                    return animatedbuild(
                        imageList![index], animation, index, state);
                  }),
            );
          })
        ],
      ),
    );
  }

  Future<dynamic> addPhotoBottomSheet(BuildContext context) {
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
        return BlocProvider.value(
          value: _bloc,
          child: StatefulBuilder(
            builder: (BuildContext context1, StateSetter setState) {
              return Container(
                clipBehavior: Clip.hardEdge,
                padding: EdgeInsets.symmetric(horizontal: 5),
                //height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3),
                    right: Radius.circular(3),
                  ),
                ),
                child: BlocBuilder<AddPostBloc, AddPostState>(
                  builder: (context, state) {
                    return ListView(
                      shrinkWrap: true,
                      physics: BouncingScrollPhysics(),
                      padding: EdgeInsets.all(24),
                      children: [
                        ListTile(
                          shape: Border(
                            bottom: BorderSide(
                              width: 1,
                              color: AppColors.lightGrey.withOpacity(0.3),
                            ),
                          ),
                          onTap: () async {
                            Navigator.pop(context);
                            _uploadImages(
                              false,
                              state,
                            );
                            ;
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
                          onTap: () async {
                            Navigator.pop(context);
                            _uploadImages(true, state);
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
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  AnimatedContainer mentionListWidget(
      BuildContext context, HomeStates state, AddPostState state1) {
    /*
    mentionListController.addListener(
      () {
        if (state1.mentionsListPagination != null &&
            state1.mentionsListPagination!.next_page != null) {
          final maxScroll = mentionListController.position.maxScrollExtent;
          final currentScroll = mentionListController.offset;
          if (currentScroll >= maxScroll) {
            BlocProvider.of<AddPostBloc>(context).add(GetMentionsList(
              context,
              state1.mentionsListPagination!.next_page!,
              state.currentKey.replaceAll('@', '').split('_').last.trim(),
            ));
          }
        }
      },
    );
*/
    return AnimatedContainer(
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
      child: state1.mentionsListLoading && state1.mentionsList.length == 0
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.font,
              ),
            )
          : GestureDetector(
              onVerticalDragDown: (details) {
                /*
                if (state1.mentionsListPagination != null &&
                    state1.mentionsListPagination!.next_page != null) {
                  final maxScroll =
                      mentionListController.position.maxScrollExtent;
                  final currentScroll = mentionListController.offset;
                  if (currentScroll >= maxScroll) {
                    print(
                        "###########################1111111111######################");
                    BlocProvider.of<AddPostBloc>(context).add(GetMentionsList(
                      context,
                      state1.mentionsListPagination!.next_page!,
                      state.currentKey
                          .replaceAll('@', '')
                          .split('_')
                          .last
                          .trim(),
                    ));
                  }
                }
                */
              },
              child: ListView.separated(
                controller: mentionListController,
                //physics: BouncingScrollPhysics(),
                padding: EdgeInsets.only(top: 5),
                itemBuilder: (context, index) {
                  if (index == state1.mentionsList.length) {
                    return InkWell(
                      onTap: () {
                        if (state1.mentionsListPagination != null &&
                            state1.mentionsListPagination!.next_page != null) {
                          print(
                              "###########################1111111111######################");
                          BlocProvider.of<AddPostBloc>(context)
                              .add(GetMentionsList(
                            context,
                            state1.mentionsListPagination!.next_page!,
                            state.currentKey
                                .replaceAll('@', '')
                                .split('_')
                                .last
                                .trim(),
                          ));
                        }
                      },
                      child: Center(
                        child: Container(
                          height: 40,
                          width: 40,
                          margin: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(20),
                            ),
                            color: AppColors.secondColor.withOpacity(0.3),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.blackColor.withOpacity(0.05),
                                blurRadius: 2,
                                spreadRadius: 1.5,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          child: Icon(
                            Icons.refresh,
                            color: AppColors.secondColor,
                          ),
                        ),
                      ),
                    );
                    /*
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(6.0),
                        child: SizedBox(
                          width: 15,
                          height: 15,
                          child: CircularProgressIndicator(
                            color: AppColors.font,
                            strokeWidth: 2,
                          ),
                        ),
                      ),
                    );
                    */
                  } else {
                    return mentionListItem(state1, index, state, context);
                  }
                },
                separatorBuilder: (context, index) {
                  return Divider(
                    height: 3,
                  );
                },
                itemCount: state1.mentionsListPagination != null &&
                        state1.mentionsListPagination!.next_page != null
                    ? state1.mentionsList.length + 1
                    : state1.mentionsList.length,
              ),
            ),
    );
  }

  CustomeElevatedButton PublishButton(
      BuildContext context, bool isAdd, AddPostState state1) {
    return CustomeElevatedButton(
      text: getLang(context, isAdd ? LangKey.Publish : LangKey.UpdatePost),
      type: 3,
      child: state1.currentState == StateEnum.loading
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
        if (isAdd) {
          if (state1.currentState == StateEnum.loading) {
            return;
          }
          String caption = PostContentController!.text;
          List<XFile> pickedFiles = [];
          for (var i = 0; i < imageList!.length; i++) {
            pickedFiles.add(imageList![i]['XFile']);
          }
          List<TagModel> Tags = Tag.GetTagsFromCaption(caption);
          List<MentionModel> Mentions = [];
          for (var element in MentionsList) {
            if (caption.contains(element.source_text ?? '')) {
              if (Mentions.where((e) => e.id == element.id).isEmpty) {
                Mentions.add(element);
              }
            }
          }
          MentionsList = [];
          BlocProvider.of<AddPostBloc>(context).add(
            AddPostE(
                context, pickedFiles, caption, MediaTypes.post, Tags, Mentions),
          );
        }
      },
    );
  }

  CustomTextFormField PostContentInput(HomeStates state, BuildContext context) {
    return CustomTextFormField(
      type: 3,
      controller: PostContentController,
      labelText: "",
      maxLines: null,
      validatorFun: (p0) {
        return "";
      },
      onChangeFun: (p0) {
        if (textCurrentLength > PostContentController!.text.length) {
          textCurrentLength = PostContentController!.text.length;
          int cuurentPosition = PostContentController!.selection.baseOffset;
          for (var i = cuurentPosition - 1; i >= 0; i--) {
            if (PostContentController!.text[i] == " " ||
                PostContentController!.text[i] == "\n") {
              break;
            } else if (PostContentController!.text[i] == "@") {
              int endForeDelete = textCurrentLength;
              print(state.currentKey);
              for (var j = i; j < textCurrentLength; j++) {
                if (PostContentController!.text[j] == " " ||
                    PostContentController!.text[j] == "\n") {
                  endForeDelete = j;
                  break;
                }
              }
              PostContentController!.text = PostContentController!.text
                  .replaceRange(i, endForeDelete, "");
              PostContentController!.selection =
                  TextSelection.fromPosition(TextPosition(offset: i));
              textCurrentLength = PostContentController!.text.length;
              break;
            }
          }
          state.AtSignUsersListHeight = 0;
          state.AtSignUsersListTopPostion = 148;
          context.read<HomeBlocs>().add(Emit());
        } else {
          textCurrentLength = PostContentController!.text.length;
          if (p0 != null) {
            if (p0.trim().endsWith('@')) {
              start = true;
              state.currentKey = '@';
              if (p0.contains('@') && state.AtSignUsersListHeight == 0) {
                state.AtSignUsersListHeight = 150;
                state.AtSignUsersListTopPostion = 0;
                context.read<HomeBlocs>().add(Emit());
              }

              BlocProvider.of<AddPostBloc>(context)
                  .add(GetMentionsList(context, 1, ''));
            }
          }
        }
        return "";
      },
      onDetectionTypedFun: (p0) {
        state.currentKey = p0!.trim();
        if (textCurrentLength <= PostContentController!.text.length && start) {
          if (p0.contains('@') && state.AtSignUsersListHeight == 0) {
            state.AtSignUsersListHeight = 150;
            state.AtSignUsersListTopPostion = 0;
            context.read<HomeBlocs>().add(Emit());
          }
          if (p0.contains('@')) {
            if (delete) {
              delete = false;
            } else {
              String key = p0.replaceAll('@', '').split('_').last.trim();
              if (key.length > 0) {
                BlocProvider.of<AddPostBloc>(context)
                    .add(GetMentionsList(context, 1, key));
              }
            }
          }
        }
        return "";
      },
      onDetectionFinishedFun: () {
        start = false;
        state.AtSignUsersListHeight = 0;
        state.AtSignUsersListTopPostion = 148;
        context.read<HomeBlocs>().add(Emit());
      },
    );
  }

  InkWell mentionListItem(
      AddPostState state1, int index, HomeStates state, BuildContext context) {
    return InkWell(
      onTap: () {
        String name = state1.mentionsList[index].name!.replaceAll(' ', '_');
        String key = state.currentKey;
        if (PostContentController!.text.lastIndexOf('@') - 1 < 0 ||
            PostContentController!
                    .text[PostContentController!.text.lastIndexOf('@') - 1] ==
                "\n" ||
            PostContentController!
                    .text[PostContentController!.text.lastIndexOf('@') - 1] ==
                " ") {
          PostContentController!.text = PostContentController!.text
                  .replaceFirst(key, "@${name} ",
                      PostContentController!.text.lastIndexOf('@'))
                  .trim() +
              " ";
        } else {
          PostContentController!.text = PostContentController!.text
                  .replaceFirst(key, " @${name} ",
                      PostContentController!.text.lastIndexOf('@'))
                  .trim() +
              " ";
        }

        textCurrentLength = PostContentController!.text.length;
        PostContentController!.selection = TextSelection.fromPosition(
            TextPosition(offset: PostContentController!.text.length));
        MentionsList.add(MentionModel(
          id: state1.mentionsList[index].id.toString(),
          source_text: "@${name}",
        ));
        state.AtSignUsersListHeight = 0;
        state.AtSignUsersListTopPostion = 148;
        state.currentKey = "";
        start = false;
        context.read<HomeBlocs>().add(Emit());
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        child: Text(
          state1.mentionsList[index].name ?? '',
          style: TextStyle(
            color: AppColors.blackColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
*/
/*
  _uploadImages(bool IsCamera, AddPostState state) async {
    if (IsCamera) {
      XFile? pickedFile = await ImagePicker().pickImage(
          source: IsCamera ? ImageSource.camera : ImageSource.gallery);
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);
        insertSingleItem(imageFile, pickedFile, state);
        setState(() {});
      }
    } else {
      List<XFile>? pickedFiles = await ImagePicker().pickMultiImage();
      for (int i = 0; i < pickedFiles.length; i++) {
        File imageFile = File(pickedFiles[i].path);
        insertSingleItem(
          imageFile,
          pickedFiles[i],
          state,
        );
      }
      setState(() {});
    }
  }

  void insertSingleItem(File imageFile, XFile file, AddPostState state) {
    imageList!.add(
      {
        "img": Image.file(
          imageFile,
          fit: BoxFit.cover,
        ),
        "imageFile": imageFile,
        "XFile": file,
        "width": 95.00
      },
    );
    listKey.currentState!.insertItem(imageList!.length - 1);
  }

  void removeSingleItems(int index, AddPostState state) {
    var item = imageList!.removeAt(index);
    AnimatedListRemovedItemBuilder builder = (context, animation) {
      return animatedbuild(item, animation, index, state);
    };
    listKey.currentState!.removeItem(index, builder);
  }

  removeItem(int index, AddPostState state) async {
    await Future.delayed(Duration(milliseconds: 300));
    imageList!.removeAt(index);
    setState(() {});
  }

  Widget animatedbuild(
      var item, Animation<double> animation, int index, AddPostState state) {
    return SizeTransition(
      sizeFactor: animation,
      child: Container(
        height: 53,
        width: 53,
        margin: EdgeInsets.only(right: 14),
        decoration: BoxDecoration(
          color: AppColors.lightGrey,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                ),
                child: item['img']),
            Positioned(
              width: 22,
              height: 22,
              top: 0,
              right: 0,
              child: InkWell(
                onTap: () {
                  removeSingleItems(index, state);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(5),
                    bottomRight: Radius.circular(8),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 15.0,
                      sigmaY: 15.0,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: SvgIcon(SvgIcons.closeBtnWhite),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
*/
}

/*
void ClearPhotoList(AddPostState state) {
  if (state.currentState == StateEnum.Success) {
    imageList = [];
  }
}
*/
// CustomPainter class to for the header curved-container size.width
class HeaderCurvedContainer extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    Paint paint = Paint()..color = AppColors.whiteColor;
    double r = 10;
    double h = 70;
    double topPadding = 24;
    double w = size.width;
    Path path = Path()
      ..lineTo(0, h - r + topPadding)
      ..quadraticBezierTo(0, h + topPadding, r, h + topPadding)
      ..lineTo(w - r, h + topPadding)
      ..quadraticBezierTo(w, h + topPadding, w, h + topPadding - r)
      ..lineTo(w, r + topPadding)
      ..quadraticBezierTo(w, 0 + topPadding, w - r, 0 + topPadding)
      ..lineTo(r, 0 + topPadding)
      ..quadraticBezierTo(0, 0 + topPadding, 0, r + topPadding)
      ..addArc(
        Rect.fromCircle(center: Offset((w / 2), topPadding - 0.1), radius: 36),
        (22 / 7) * 2,
        (4 * (22 / 7) / 4) - 0.006,
      )
      ..close();
    canvas.drawShadow(path, AppColors.lightGrey, 2.0, false);
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
