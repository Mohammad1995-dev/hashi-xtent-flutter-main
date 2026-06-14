import 'dart:io';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/main_sdk/apis/user/days.dart';
import 'package:hashi/main_sdk/apis/user/linksTypes.dart';
import 'package:hashi/main_sdk/apis/user/model/link_model.dart';
import 'package:hashi/main_sdk/apis/user/model/period_model.dart';
import 'package:hashi/main_sdk/apis/user/model/profile_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ProfileInformation/bloc/profile_info_bloc.dart';
import 'package:hashi/ui/Pages/ProfileInformation/bloc/profile_info_event.dart';
import 'package:hashi/ui/Pages/ProfileInformation/bloc/profile_info_state.dart';
import 'package:hashi/ui/Widgets/customTextFieldSearch.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';
import 'package:image_picker/image_picker.dart';

import '../../Widgets/user_type_container/user_type_widget.dart';

class ProfileInformation extends StatefulWidget {
  const ProfileInformation({super.key});

  @override
  State<ProfileInformation> createState() => _ProfileInformationState();
}

class _ProfileInformationState extends State<ProfileInformation> {
  TextEditingController? controllerName = new TextEditingController(text: "");
  TextEditingController? controllerEmailAddress =
      new TextEditingController(text: "");
  TextEditingController? controllerBio = new TextEditingController(text: "");
  TextEditingController? controllerOverview =
      new TextEditingController(text: "");
  TextEditingController? controllerMob = new TextEditingController(text: "");
  TextEditingController CategoryController =
      new TextEditingController(text: "");
  List<String> LinksTypeList = [
    LinksTypes.website,
    LinksTypes.linktree,
    LinksTypes.facebook,
    LinksTypes.instagram,
    LinksTypes.youtube,
  ];

  List<TextEditingController> LinksControllerList = [
    new TextEditingController(text: ""),
    new TextEditingController(text: ""),
    new TextEditingController(text: ""),
    new TextEditingController(text: ""),
    new TextEditingController(text: ""),
  ];
  List<String> workingList = [
    'SUN',
    'MON',
    'TUE',
    'WED',
    'THU',
    'FRI',
    'SAT',
  ];
  List<String> daysList = [
    Days.sun,
    Days.mon,
    Days.tue,
    Days.wed,
    Days.thu,
    Days.fri,
    Days.sat,
  ];
  List<String> OpenList = [
    "",
    "",
    "",
    "",
    "",
    "",
    "",
  ];
  List<String> CloseList = [
    "",
    "",
    "",
    "",
    "",
    "",
    "",
  ];
  File? coverImage;
  File? avatarImage;
  late UserModel? currentUser;
  uploadImages(bool IsCamera, int Type) async {
    XFile? pickedFile = await ImagePicker()
        .pickImage(source: IsCamera ? ImageSource.camera : ImageSource.gallery);
    if (pickedFile != null) {
      if (Type == 0)
        coverImage = File(pickedFile.path);
      else
        avatarImage = File(pickedFile.path);
      setState(() {});
    }
  }

  double animateHeight = 160;
  double size = 10;
  double? padding;
  @override
  void initState() {
    Future.delayed(
      const Duration(milliseconds: 40),
      () {
        setState(() {
          animateHeight = 0;
          size = 16;
          padding = 0;
        });
      },
    );
    currentUser = LocalStorageService().loadUserModel();
    loadDef();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';
    padding = padding ?? MediaQuery.of(context).size.width - 80;
    return Scaffold(
      body: Stack(
        children: [
          BlocProvider(
            create: (context) =>
                ProfileInfoBloc()..add(GetAllBusinessCategory()),
            child: BlocBuilder<ProfileInfoBloc, ProfileInfoState>(
              builder: (context, state) {
                if (state.selectedBusiness != null) {
                  CategoryController.text = state.selectedBusiness!.title ?? '';
                }
                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  physics: BouncingScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 135,
                    ),
                    Container(
                      clipBehavior: Clip.hardEdge,
                      height: 160,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.circular(10),
                        ),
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
                      child: Stack(
                        children: [
                          InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                context,
                                Routes.imageShow,
                                arguments: ImageArguments(imageList: [
                                  AttachmentResModel(
                                      asset: currentUser!.cover!,
                                      type: 'image'),
                                ], selected: 0),
                              );
                            },
                            child: SizedBox.expand(
                              child: coverImage != null
                                  ? Image.file(
                                      coverImage!,
                                      fit: BoxFit.cover,
                                    )
                                  : CachedNetworkImage(
                                      imageUrl: currentUser!.cover!,
                                      fit: BoxFit.cover,
                                      errorWidget: (context, url, error) {
                                        return Container();
                                      },
                                    ),
                            ),
                          ),
                          Positioned(
                            top: 14,
                            left: isArabic ? 14 : null,
                            right: isArabic ? null : 14,
                            height: 28,
                            width: 120,
                            child: InkWell(
                              onTap: () async {
                                showModalBottomSheet(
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
                                      builder: (BuildContext context1,
                                          StateSetter setState) {
                                        return Container(
                                          clipBehavior: Clip.hardEdge,
                                          padding: EdgeInsets.symmetric(
                                              horizontal: 5),
                                          //height: 240,
                                          decoration: BoxDecoration(
                                            borderRadius:
                                                BorderRadius.horizontal(
                                              left: Radius.circular(3),
                                              right: Radius.circular(3),
                                            ),
                                          ),
                                          child: ListView(
                                            shrinkWrap: true,
                                            physics: BouncingScrollPhysics(),
                                            padding: EdgeInsets.all(24),
                                            children: [
                                              ListTile(
                                                shape: Border(
                                                  bottom: BorderSide(
                                                    width: 1,
                                                    color: AppColors.lightGrey
                                                        .withOpacity(0.3),
                                                  ),
                                                ),
                                                onTap: () async {
                                                  Navigator.pop(context);
                                                  uploadImages(false, 0);
                                                },
                                                contentPadding: EdgeInsets.zero,
                                                leading: Icon(
                                                  Icons.collections_outlined,
                                                  color: AppColors.font,
                                                  size: 30,
                                                ),
                                                title: Text(
                                                  getTrans(LangKey.FromGallery),
                                                  style: TextStyle(
                                                    fontWeight: FontWeight.w400,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                              ListTile(
                                                onTap: () async {
                                                  Navigator.pop(context);
                                                  uploadImages(true, 0);
                                                },
                                                contentPadding: EdgeInsets.zero,
                                                leading: SvgIcon(
                                                  SvgIcons.camera,
                                                  size: 30,
                                                ),
                                                title: Text(
                                                  getTrans(LangKey.TakeAPhoto),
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
                              },
                              child: Container(
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(5),
                                  ),
                                  color: AppColors.whiteColor.withOpacity(0.5),
                                ),
                                child: ClipRRect(
                                  borderRadius: BorderRadius.all(
                                    Radius.circular(5),
                                  ),
                                  child: BackdropFilter(
                                    filter: ImageFilter.blur(
                                      sigmaX: 10.0,
                                      sigmaY: 10.0,
                                    ),
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Padding(
                                          padding: const EdgeInsets.all(3.0),
                                          child: SvgIcon(SvgIcons.camera),
                                        ),
                                        Text(
                                          getTrans(LangKey.ChangePhoto),
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.font,
                                          ),
                                        )
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Container(
                        height: 80,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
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
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            Padding(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 16),
                              child: Stack(
                                clipBehavior: Clip.none,
                                children: [
                                  Container(
                                      clipBehavior: Clip.hardEdge,
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                        color: AppColors.whiteColor,
                                      ),
                                      child: avatarImage != null
                                          ? Image.file(
                                              avatarImage!,
                                              fit: BoxFit.fill,
                                            )
                                          : CachedNetworkImage(
                                              imageUrl: currentUser!.avatar!,
                                              fit: BoxFit.fill,
                                            ) /*
                                    CircleAvatar(
                                      backgroundColor: AppColors.homeBackGround,
                                      child: SizedBox(
                                        height: 55,
                                        width: 55,
                                        child: CircleAvatar(
                                          
                                          radius: 30,
                                          backgroundColor:
                                              AppColors.font.withOpacity(0.1),
                                          child: avatarImage != null
                                              ? Image.file(
                                                  avatarImage!,
                                                  fit: BoxFit.cover,
                                                )
                                              : Image.asset(
                                                  Assets.company,
                                                  fit: BoxFit.cover,
                                                ),
                                        ),
                                      ),
                                    ),*/
                                      ),
                                  Positioned(
                                    bottom: 8,
                                    right: -4,
                                    child: InkWell(
                                      onTap: () async {
                                        showModalBottomSheet(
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
                                              builder: (BuildContext context1,
                                                  StateSetter setState) {
                                                return Container(
                                                  clipBehavior: Clip.hardEdge,
                                                  padding: EdgeInsets.symmetric(
                                                      horizontal: 5),
                                                  //height: 240,
                                                  decoration: BoxDecoration(
                                                    borderRadius:
                                                        BorderRadius.horizontal(
                                                      left: Radius.circular(3),
                                                      right: Radius.circular(3),
                                                    ),
                                                  ),
                                                  child: ListView(
                                                    shrinkWrap: true,
                                                    physics:
                                                        BouncingScrollPhysics(),
                                                    padding: EdgeInsets.all(24),
                                                    children: [
                                                      ListTile(
                                                        shape: Border(
                                                          bottom: BorderSide(
                                                            width: 1,
                                                            color: AppColors
                                                                .lightGrey
                                                                .withOpacity(
                                                                    0.3),
                                                          ),
                                                        ),
                                                        onTap: () async {
                                                          Navigator.pop(
                                                              context);
                                                          uploadImages(
                                                              false, 1);
                                                        },
                                                        contentPadding:
                                                            EdgeInsets.zero,
                                                        leading: Icon(
                                                          Icons
                                                              .collections_outlined,
                                                          color: AppColors.font,
                                                          size: 30,
                                                        ),
                                                        title: Text(
                                                          getTrans(LangKey
                                                              .FromGallery),
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w400,
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                      ),
                                                      ListTile(
                                                        onTap: () async {
                                                          Navigator.pop(
                                                              context);
                                                          uploadImages(true, 1);
                                                        },
                                                        contentPadding:
                                                            EdgeInsets.zero,
                                                        leading: SvgIcon(
                                                          SvgIcons.camera,
                                                          size: 30,
                                                        ),
                                                        title: Text(
                                                          getTrans(LangKey
                                                              .TakeAPhoto),
                                                          style: TextStyle(
                                                            fontWeight:
                                                                FontWeight.w400,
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
                                      },
                                      child: Container(
                                        width: 24,
                                        height: 24,
                                        padding: EdgeInsets.all(5),
                                        decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(30),
                                          color: AppColors.whiteColor,
                                          boxShadow: [
                                            BoxShadow(
                                              color: AppColors.blackColor
                                                  .withOpacity(0.3),
                                              blurRadius: 4,
                                              spreadRadius: 0.5,
                                              offset: Offset(2, 2),
                                            )
                                          ],
                                        ),
                                        child: SvgIcon(
                                          SvgIcons.camera,
                                          size: 20,
                                        ),
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            ),
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  children: [
                                    // salek
                                    // if (AppLoginType.type ==
                                    //     AppLoginType.Business)
                                    //   SvgIcon(
                                    //     SvgIcons.businessLogo,
                                    //     size: 24,
                                    //   ),
                                    Text(
                                      currentUser!.name!,
                                      style: TextStyle(
                                        fontWeight: FontWeight.w600,
                                        fontSize: 16,
                                      ),
                                    )
                                  ],
                                ),
                                if (AppLoginType.type == AppLoginType.Business)
                                  UserTypeContainer(isBusiness: true,)
                                else
                                  UserTypeContainer(isBusiness: false,),
                                if (AppLoginType.type == AppLoginType.Business)
                                  Padding(
                                    padding: const EdgeInsets.only(left: 5),
                                    child: Text(
                                      currentUser!.followers_count.toString() +
                                          ' ${getTrans(LangKey.Followers)}',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w400,
                                        fontSize: 12,
                                        color: AppColors.darkGrey,
                                      ),
                                    ),
                                  )
                              ],
                            )
                          ],
                        ),
                      ),
                    ),
                    if (LocalStorageService().loginType ==
                        AppLoginType.Business)
                      Column(
                        children: [
                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            child: Row(
                              children: [
                                Text(
                                  getTrans(LangKey.WorkingHours),
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            clipBehavior: Clip.hardEdge,
                            decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                color: AppColors.whiteColor),
                            child: Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child: Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.center,
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      SizedBox(
                                        width: 35,
                                        child: Center(
                                          child: Text(
                                            "Day",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      Spacer(),
                                      Expanded(
                                        child: Center(
                                          child: Text(
                                            "Open",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 14,
                                      ),
                                      Expanded(
                                        child: Center(
                                          child: Text(
                                            "Close",
                                            style: TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                      SizedBox(
                                        width: 40,
                                      )
                                    ],
                                  ),
                                ),
                                Divider(
                                  thickness: 1,
                                  height: 1,
                                ),
                                ListView.separated(
                                    padding: EdgeInsets.all(14),
                                    shrinkWrap: true,
                                    physics: NeverScrollableScrollPhysics(),
                                    itemBuilder: (context, index) {
                                      return Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.center,
                                        mainAxisAlignment:
                                            MainAxisAlignment.end,
                                        children: [
                                          SizedBox(
                                            width: 35,
                                            child: Text(
                                              workingList[index],
                                              style: TextStyle(fontSize: 12),
                                            ),
                                          ),
                                          Spacer(),
                                          Expanded(
                                              child: InkWell(
                                            onTap: () async {
                                              TimeOfDay? selectedTime =
                                                  await showTimePicker(
                                                initialTime: OpenList[index] ==
                                                        ""
                                                    ? TimeOfDay.now()
                                                    : TimeOfDay(
                                                        hour: int.parse(
                                                            OpenList[index]
                                                                .substring(
                                                                    0, 2)),
                                                        minute: int.parse(
                                                            OpenList[index]
                                                                .substring(3))),
                                                context: context,
                                                builder: (BuildContext context,
                                                    Widget? child) {
                                                  return Theme(
                                                    data: Theme.of(context)
                                                        .copyWith(
                                                      colorScheme:
                                                          ColorScheme.light(
                                                        primary: AppColors.font,
                                                        //surface: AppColors.secondColor,
                                                      ),
                                                    ),
                                                    child: MediaQuery(
                                                      data: MediaQuery.of(
                                                              context)
                                                          .copyWith(
                                                              alwaysUse24HourFormat:
                                                                  true),
                                                      child: child!,
                                                    ),
                                                  );
                                                },
                                                cancelText:
                                                    getTrans(LangKey.Cancel),
                                                confirmText:
                                                    getTrans(LangKey.Confirm),
                                                helpText:
                                                    "${getTrans(LangKey.SelectOpenTimeOn)} ${workingList[index]}",
                                                hourLabelText:
                                                    getTrans(LangKey.Hour),
                                                minuteLabelText:
                                                    getTrans(LangKey.Minute),
                                              );
                                              if (selectedTime != null) {
                                                OpenList[index] =
                                                    "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                setState(() {});
                                              }
                                            },
                                            child: Container(
                                              width: 40,
                                              height: 45,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  width: 1,
                                                  color: AppColors.lightGrey,
                                                ),
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(5),
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  OpenList[index],
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )),
                                          SizedBox(
                                            width: 14,
                                          ),
                                          Expanded(
                                              child: InkWell(
                                            onTap: () async {
                                              TimeOfDay? selectedTime =
                                                  await showTimePicker(
                                                initialTime: CloseList[index] ==
                                                        ""
                                                    ? TimeOfDay.now()
                                                    : TimeOfDay(
                                                        hour: int.parse(
                                                            CloseList[index]
                                                                .substring(
                                                                    0, 2)),
                                                        minute: int.parse(
                                                            CloseList[index]
                                                                .substring(3))),
                                                context: context,
                                                builder: (BuildContext context,
                                                    Widget? child) {
                                                  return Theme(
                                                    data: Theme.of(context)
                                                        .copyWith(
                                                      colorScheme:
                                                          ColorScheme.light(
                                                        primary: AppColors.font,
                                                        //surface: AppColors.secondColor,
                                                      ),
                                                    ),
                                                    child: MediaQuery(
                                                      data: MediaQuery.of(
                                                              context)
                                                          .copyWith(
                                                              alwaysUse24HourFormat:
                                                                  true),
                                                      child: child!,
                                                    ),
                                                  );
                                                },
                                                cancelText:
                                                    getTrans(LangKey.Cancel),
                                                confirmText:
                                                    getTrans(LangKey.Confirm),
                                                helpText:
                                                    "${getTrans(LangKey.SelectCloseTimeOn)} ${workingList[index]}",
                                                hourLabelText:
                                                    getTrans(LangKey.Hour),
                                                minuteLabelText:
                                                    getTrans(LangKey.Minute),
                                              );
                                              if (selectedTime != null) {
                                                CloseList[index] =
                                                    "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                                                setState(() {});
                                              }
                                            },
                                            child: Container(
                                              width: 40,
                                              height: 45,
                                              decoration: BoxDecoration(
                                                border: Border.all(
                                                  width: 1,
                                                  color: AppColors.lightGrey,
                                                ),
                                                borderRadius: BorderRadius.all(
                                                  Radius.circular(5),
                                                ),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  CloseList[index],
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.w400,
                                                  ),
                                                ),
                                              ),
                                            ),
                                          )),
                                          SizedBox(
                                            width: 14,
                                          ),
                                          InkWell(
                                            onTap: () {
                                              OpenList[index] = "";
                                              CloseList[index] = "";
                                              setState(() {});
                                            },
                                            child: Icon(
                                              Icons.cancel_outlined,
                                              size: 20,
                                              color: AppColors.lightGrey,
                                            ),
                                          ),
                                        ],
                                      );
                                    },
                                    separatorBuilder: (context, index) {
                                      return SizedBox(
                                        height: 14,
                                      );
                                    },
                                    itemCount: workingList.length),
                              ],
                            ),
                          ),
                        ],
                      ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            getTrans(LangKey.GeneralInformations),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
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
                          padding: EdgeInsets.all(14),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: [
                            CustomTextFormField(
                              controller: controllerName,
                              labelText:
                                  AppLoginType.type == AppLoginType.Business
                                      ? getTrans(LangKey.BusinessName)
                                      : getTrans(LangKey.FullName),
                              validatorFun: (p0) {
                                return _validate(state, "name");
                              },
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: controllerEmailAddress,
                              labelText: getTrans(LangKey.EmailAddress),
                              validatorFun: (p0) {
                                return _validate(state, "email");
                              },
                              textInputType: TextInputType.emailAddress,
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: controllerMob,
                              labelText: getTrans(LangKey.MobileNumber),
                              validatorFun: (p0) {
                                return _validate(state, "phone_number");
                              },
                              textInputType: TextInputType.phone,
                            ),
                            if (AppLoginType.type == AppLoginType.Business)
                              SizedBox(
                                height: 14,
                              ),
                            if (AppLoginType.type == AppLoginType.Business)
                              CustomTextFieldSearch(
                                controller: CategoryController,
                                data: state.categories,
                                loading: state.loadingCategories,
                                labelText: getLang(context, LangKey.Category),
                                errorText: _validate(state, "category_id"),
                                onGetSelectedValueFun: (val) {
                                  CategoryModel categoryModel = state.categories
                                      .where((element) => element.title == val)
                                      .first;
                                  BlocProvider.of<ProfileInfoBloc>(context)
                                      .add(SelectBuisness(categoryModel));
                                  return val;
                                },
                                selectedValue: state.selectedBusiness == null
                                    ? null
                                    : state.selectedBusiness!.title,
                              ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: controllerBio,
                              labelText: getTrans(LangKey.Bio),
                              validatorFun: (p0) {
                                return _validate(state, "bio");
                              },
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: controllerOverview,
                              labelText: getTrans(LangKey.Overview),
                              validatorFun: (p0) {
                                return _validate(state, "overview");
                              },
                              textInputType: TextInputType.multiline,
                              textInputAction: TextInputAction.newline,
                              maxLines: null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            getTrans(LangKey.Links),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.all(
                            Radius.circular(10),
                          ),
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
                          padding: EdgeInsets.all(14),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: [
                            CustomTextFormField(
                              controller: LinksControllerList[0],
                              labelText: getTrans(LangKey.Website),
                              validatorFun: null,
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: LinksControllerList[1],
                              labelText: getTrans(LangKey.Linktree),
                              validatorFun: null,
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: LinksControllerList[2],
                              labelText: getTrans(LangKey.FacebookLink),
                              validatorFun: null,
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: LinksControllerList[3],
                              labelText: getTrans(LangKey.InstagramLink),
                              validatorFun: null,
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: LinksControllerList[4],
                              labelText: getTrans(LangKey.YoutubeLink),
                              validatorFun: null,
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          InkWell(
                            onTap: () {
                              showAlert(context);
                            },
                            child: Text(
                              getTrans(LangKey.DeleteAccount),
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.orange,
                              ),
                            ),
                          )
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: CustomeElevatedButton(
                              type: 3,
                              text: getTrans(LangKey.SaveChanges),
                              vPadding: 1,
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
                              onPressedFun: () {
                                if (state.currentState == StateEnum.loading) {
                                  return;
                                }
                                ProfileModel profileModel = ProfileModel();
                                profileModel.name = controllerName!.text;
                                profileModel.email =
                                    controllerEmailAddress!.text.trim();
                                profileModel.phone_number = controllerMob!.text;
                                profileModel.category_id =
                                    state.selectedBusiness == null
                                        ? null
                                        : state.selectedBusiness!.id;
                                profileModel.bio = controllerBio!.text;
                                profileModel.overview =
                                    controllerOverview!.text;
                                profileModel.cover = coverImage;
                                profileModel.avatar = avatarImage;
                                PeriodModel period;
                                profileModel.periods = [];
                                for (var i = 0; i < 7; i++) {
                                  period = PeriodModel();
                                  period.day = daysList[i];
                                  period.open = OpenList[i];
                                  period.close = CloseList[i];
                                  profileModel.periods!.add(period);
                                }
                                LinkModel link;
                                profileModel.links = [];
                                for (var i = 0; i < 5; i++) {
                                  link = LinkModel();
                                  link.type = LinksTypeList[i];
                                  link.link = LinksControllerList[i].text;
                                  profileModel.links!.add(link);
                                }
                                BlocProvider.of<ProfileInfoBloc>(context)
                                    .add(UpdateProfile(profileModel, context));
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          /*
          Column(
            children: [
              SizedBox(
                height: 55,
              ),
              AnimatedContainer(
                duration: Duration(milliseconds: 300),
                height: animateHeight,
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: SettingSubPageHeader(context, "Profile informations",
                    fontSize: size, padding: padding ?? 0),
              ),
            ],
          ),
          */
          SizedBox(
            height: 133,
            child: Container(
              color: AppColors.homeBackGround,
              child: Column(
                children: [
                  SizedBox(
                    height: 55,
                  ),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: animateHeight,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: SettingSubPageHeader(
                        context, getTrans(LangKey.ProfileInformations),
                        fontSize: size, padding: padding ?? 0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _validate(ProfileInfoState state, String field) {
    if (state.InvalidFields != null) if (state.InvalidFields!.invalid_fields
        .where((element) => element.field == field)
        .isNotEmpty) {
      return state.InvalidFields!.invalid_fields
          .firstWhere((element) => element.field == field)
          .message;
    }
    return null;
  }

  Future<dynamic> showAlert(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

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
        return Container(
          height: 300,
          clipBehavior: Clip.hardEdge,
          padding: EdgeInsets.only(
            right: 14,
            left: 14,
            top: 14,
            bottom: 14,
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
          child: Column(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SvgIcon(
                SvgIcons.infoColored,
                size: 60,
              ),
              Text(
                getTrans(LangKey.Alert),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                getTrans(LangKey.ConfirmDeleteAccount),
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w400,
                  color: AppColors.darkGrey,
                ),
              ),
              Row(
                children: [
                  Expanded(
                    child: CustomeElevatedButton(
                      text: getTrans(LangKey.Cancel),
                      type: 3,
                      fontColor: AppColors.font,
                      color: AppColors.whiteColor,
                      onPressedFun: () {
                        Navigator.of(context).pop();
                      },
                    ),
                  ),
                  SizedBox(
                    width: 14,
                  ),
                  Expanded(
                    child: CustomeElevatedButton(
                      text: getTrans(LangKey.Delete),
                      color: AppColors.redColor,
                      fontColor: AppColors.whiteColor,
                      onPressedFun: () {
                        Navigator.pushNamed(context, Routes.deactivateAccount);
                      },
                    ),
                  ),
                ],
              )
            ],
          ),
        );
      },
    );
  }

  void loadDef() {
    controllerName!.text = currentUser!.name ?? '';
    controllerBio!.text = currentUser!.bio ?? '';
    controllerEmailAddress!.text = currentUser!.email ?? '';
    controllerMob!.text = currentUser!.phone_number ?? '';
    controllerOverview!.text = currentUser!.overview ?? '';
    if (currentUser!.links != null) {
      for (var i = 0; i < currentUser!.links!.length; i++) {
        switch (currentUser!.links![i].type) {
          case LinksTypes.website:
            LinksControllerList[0].text = currentUser!.links![i].link ?? '';
            break;

          case LinksTypes.linktree:
            LinksControllerList[1].text = currentUser!.links![i].link ?? '';
            break;

          case LinksTypes.facebook:
            LinksControllerList[2].text = currentUser!.links![i].link ?? '';
            break;

          case LinksTypes.instagram:
            LinksControllerList[3].text = currentUser!.links![i].link ?? '';
            break;

          case LinksTypes.youtube:
            LinksControllerList[4].text = currentUser!.links![i].link ?? '';
            break;
          default:
        }
      }
    }
    if (currentUser!.periods != null) {
      for (var i = 0; i < currentUser!.periods!.length; i++) {
        switch (currentUser!.periods![i].day) {
          case Days.sun:
            OpenList[0] = currentUser!.periods![i].open ?? '';
            CloseList[0] = currentUser!.periods![i].close ?? '';
            break;

          case Days.mon:
            OpenList[1] = currentUser!.periods![i].open ?? '';
            CloseList[1] = currentUser!.periods![i].close ?? '';
            break;

          case Days.tue:
            OpenList[2] = currentUser!.periods![i].open ?? '';
            CloseList[2] = currentUser!.periods![i].close ?? '';
            break;

          case Days.wed:
            OpenList[3] = currentUser!.periods![i].open ?? '';
            CloseList[3] = currentUser!.periods![i].close ?? '';
            break;

          case Days.thu:
            OpenList[4] = currentUser!.periods![i].open ?? '';
            CloseList[4] = currentUser!.periods![i].close ?? '';
            break;

          case Days.fri:
            OpenList[5] = currentUser!.periods![i].open ?? '';
            CloseList[5] = currentUser!.periods![i].close ?? '';
            break;

          case Days.sat:
            OpenList[6] = currentUser!.periods![i].open ?? '';
            CloseList[6] = currentUser!.periods![i].close ?? '';
            break;
          default:
        }
      }
    }
  }
}
