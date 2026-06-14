import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:story_view/story_view.dart';

class StoryTest extends StatelessWidget {
  final StoryController controller = StoryController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Delicious Ghanaian Meals"),
      ),
      body: Container(
        margin: EdgeInsets.all(
          8,
        ),
        child: ListView(
          children: <Widget>[
            Container(
              height: 300,
              child: StoryView(
                controller: controller,
                storyItems: [
                  StoryItem.text(
                    title:
                        "Hello world!\nHave a look at some great Ghanaian delicacies. I'm sorry if your mouth waters. \n\nTap!",
                    backgroundColor: Colors.orange,
                    roundedTop: true,
                  ),
                  // StoryItem.inlineImage(
                  //   NetworkImage(
                  //       "https://image.ibb.co/gCZFbx/Banku-and-tilapia.jpg"),
                  //   caption: Text(
                  //     "Banku & Tilapia. The food to keep you charged whole day.\n#1 Local food.",
                  //     style: TextStyle(
                  //       color: Colors.white,
                  //       backgroundColor: Colors.black54,
                  //       fontSize: 17,
                  //     ),
                  //   ),
                  // ),
                  StoryItem.inlineImage(
                    url:
                        "https://image.ibb.co/cU4WGx/Omotuo-Groundnut-Soup-braperucci-com-1.jpg",
                    controller: controller,
                    caption: Text(
                      "Omotuo & Nkatekwan; You will love this meal if taken as supper.",
                      style: TextStyle(
                        color: Colors.white,
                        backgroundColor: Colors.black54,
                        fontSize: 17,
                      ),
                    ),
                  ),
                  StoryItem.inlineImage(
                    url:
                        "https://media.giphy.com/media/5GoVLqeAOo6PK/giphy.gif",
                    controller: controller,
                    caption: Text(
                      "Hektas, sektas and skatad",
                      style: TextStyle(
                        color: Colors.white,
                        backgroundColor: Colors.black54,
                        fontSize: 17,
                      ),
                    ),
                  )
                ],
                onStoryShow: (s) {
                  print("Showing a story");
                },
                onComplete: () {
                  print("Completed a cycle");
                },
                progressPosition: ProgressPosition.bottom,
                repeat: false,
                inline: true,
              ),
            ),
            Material(
              child: InkWell(
                onTap: () {
                  Navigator.of(context).push(
                      MaterialPageRoute(builder: (context) => MoreStories()));
                },
                child: Container(
                  decoration: BoxDecoration(
                      color: Colors.black54,
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(8))),
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: <Widget>[
                      Icon(
                        Icons.arrow_forward,
                        color: Colors.white,
                      ),
                      SizedBox(
                        width: 16,
                      ),
                      Text(
                        "View more stories",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MoreStories extends StatefulWidget {
  @override
  _MoreStoriesState createState() => _MoreStoriesState();
}

class _MoreStoriesState extends State<MoreStories> {
  final storyController = StoryController();

  TextEditingController? Captioncontroller;
  bool isFollow = false;
  bool formatError = true;
  List<Map<String, dynamic>> LikeList = [
    {'name': 'Babel Solutions', 'follow': true, 'type': 'Business'},
    {'name': 'Sosyal burger', 'follow': false, 'type': 'Business'},
    {'name': 'Mohammad Rasheed', 'follow': false, 'type': 'Personal'},
  ];
  final currentIndex = ValueNotifier(0);
  bool isArabic = LocalStorageService().language == 'ar';
  @override
  void dispose() {
    storyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var mdw = MediaQuery.of(context).size.width;
    var mdh = MediaQuery.of(context).size.height;
    return Scaffold(
      appBar: AppBar(
        title: Text("More"),
      ),
      body: Stack(
        children: [
          StoryView(
            storyItems: [
              StoryItem(
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(
                        child: Container(
                            color: AppColors.darkGrey,
                            child: Center(child: Text("WAMERK"))),
                      ),
                    ],
                  ),
                  duration: Duration(seconds: 5)),
              StoryItem.text(
                title:
                    "I guess you'd love to see more of our food. That's great.",
                backgroundColor: Colors.blue,
              ),
              StoryItem.text(
                title: "Nice!\n\nTap to continue.",
                backgroundColor: Colors.red,
                textStyle: TextStyle(
                  fontFamily: 'Dancing',
                  fontSize: 40,
                ),
              ),
              StoryItem.pageImage(
                url:
                    "https://image.ibb.co/cU4WGx/Omotuo-Groundnut-Soup-braperucci-com-1.jpg",
                caption: "Still sampling",
                controller: storyController,
              ),
              StoryItem.pageImage(
                  url: "https://media.giphy.com/media/5GoVLqeAOo6PK/giphy.gif",
                  caption: "Working with gifs",
                  controller: storyController),
              StoryItem.pageImage(
                url:
                    "https://media.giphy.com/media/XcA8krYsrEAYXKf4UQ/giphy.gif",
                caption: "Hello, from the other side",
                controller: storyController,
              ),
              StoryItem.pageImage(
                url:
                    "https://media.giphy.com/media/XcA8krYsrEAYXKf4UQ/giphy.gif",
                caption: "Hello, from the other side2",
                controller: storyController,
              ),
            ],
            onStoryShow: (s) {
              print("Showing a story");
            },
            onComplete: () {
              print("Completed a cycle");
            },
            progressPosition: ProgressPosition.top,
            repeat: false,
            controller: storyController,
          ),
          Positioned(
            top: 80,
            left: 15,
            child: InkWell(
              onTap: () {
                showLikes(context, isLike: false);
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
                    '1000 ' + getLang(context, LangKey.Views),
                    style: TextStyle(color: AppColors.whiteColor, fontSize: 12),
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            top: 80,
            right: 15,
            child: InkWell(
              onTap: () {
                // if (_controller!.value.isPlaying)
                // _controller!.pause();
                optionsMyStory(context);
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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  children: [
                    SvgIcon(
                      SvgIcons.likeWhite,
                      size: 20,
                    ),
                    SizedBox(
                      height: 5,
                    ),
                    InkWell(
                      onTap: () {
                        showLikes(context);
                      },
                      child: Text(
                        '1000',
                        style: TextStyle(
                            color: AppColors.whiteColor,
                            fontSize: 14,
                            fontWeight: FontWeight.w600),
                      ),
                    )
                  ],
                ),
                SizedBox(
                  height: 24,
                ),
                InkWell(
                  onTap: () {
                    optionsComments(context);
                  },
                  child: Column(
                    children: [
                      SvgIcon(
                        SvgIcons.comment,
                        size: 34,
                      ),
                      SizedBox(
                        height: 5,
                      ),
                      Text(
                        '300',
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
                SizedBox(
                  width: mdw,
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 30,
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
                          if (LocalStorageService().loginType ==
                              AppLoginType.Personal)
                            Row(
                              children: [
                                Text(
                                  'Mohammad Rasheed',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.whiteColor),
                                ),
                              ],
                            ),
                          if (LocalStorageService().loginType ==
                              AppLoginType.Business)
                            Row(
                              children: [
                                SvgIcon(
                                  SvgIcons.businessLogo,
                                  size: 24,
                                ),
                                Text(
                                  'Babel Solutions',
                                  style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.whiteColor),
                                ),
                              ],
                            ),
                          Padding(
                            padding: const EdgeInsets.only(left: 6),
                            child: Text(
                              '1 Hour ago',
                              style: TextStyle(
                                  fontSize: 10, color: AppColors.whiteColor),
                            ),
                          )
                        ],
                      ),
                      /*
                                      SizedBox(
                                        width: !isFollow ? mdw * 0.2 : mdw * 0.2 - 20,
                                      ),*/
                      Spacer(),
                      if (LocalStorageService().loginType ==
                          AppLoginType.Business)
                        InkWell(
                          onTap: () {
                            setState(() {
                              isFollow = !isFollow;
                            });
                          },
                          child: Container(
                            height: 35,
                            padding: EdgeInsets.symmetric(horizontal: 10),
                            decoration: BoxDecoration(
                              color: isFollow
                                  ? AppColors.whiteColor.withOpacity(0.2)
                                  : AppColors.transparent,
                              border: Border.all(
                                  color: AppColors.whiteColor, width: 1),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Center(
                              child: !isFollow
                                  ? Text(
                                      '+  ' + getLang(context, LangKey.Follow),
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
                                          getLang(context, LangKey.Following),
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.whiteColor,
                                              fontWeight: FontWeight.w600),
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
                Container(
                  padding: EdgeInsets.only(bottom: 40),
                  child: Text(
                    //'Lorem Ipsum is simply dummy text of the printing and\n typesetting industry. Lorem Ipsum has been the industrys\n standard dummy text ever since the 1500s',
                    'Lorem Ipsum is simply dummy text of the printing and typesetting industry. Lorem Ipsum has been the industrys standard dummy text ever since the 1500s',
                    style: TextStyle(fontSize: 12, color: AppColors.whiteColor),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }

  Future<dynamic> showLikes(BuildContext context, {bool isLike = true}) {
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
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                children: [
                  ButomModelSheetHeader(
                    context,
                    isLike
                        ? getLang(context, LangKey.Likes)
                        : getLang(context, LangKey.Views),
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
                                Row(
                                  children: [
                                    if (LikeList[index]['type'] == 'Business')
                                      SvgIcon(
                                        SvgIcons.businessLogo,
                                        size: 24,
                                      ),
                                    Text(
                                      LikeList[index]['name'],
                                      style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16),
                                    )
                                  ],
                                ),
                                Text(
                                  '50,000 ' +
                                      getLang(context, LangKey.Followers),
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
                                  '+  ' + getLang(context, LangKey.Follow),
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
                                      getLang(context, LangKey.Following),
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
                      itemCount: 3)
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<dynamic> optionsMyStory(BuildContext context) {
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
                    onTap: () {},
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
