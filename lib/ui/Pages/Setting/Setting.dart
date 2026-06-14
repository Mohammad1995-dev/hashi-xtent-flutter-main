import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_switch/flutter_switch.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/bloc/local_bloc.dart';
import 'package:hashi/local_storage/bloc/local_event.dart';
import 'package:hashi/local_storage/bloc/local_state.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/ContactUs/model/ContactUs_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Setting/bloc/setting_bloc.dart';
import 'package:hashi/ui/Pages/Setting/bloc/setting_event.dart';
import 'package:hashi/ui/Pages/Setting/bloc/setting_state.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

import '../../Widgets/user_type_container/user_type_widget.dart';

class Setting extends StatefulWidget {
  const Setting({super.key});

  @override
  State<Setting> createState() => _SettingState();
}

class _SettingState extends State<Setting> {
  TextEditingController? controllerFullName = new TextEditingController();
  TextEditingController? controllerPhoneNumber = new TextEditingController();
  TextEditingController? controllerEmailAddress = new TextEditingController();
  TextEditingController? controllerSubject = new TextEditingController();
  TextEditingController? controllerMessage = new TextEditingController();
  int selectedLang = 0;
  bool isChek = true;
  UserModel currentUser = LocalStorageService().loadUserModel()!;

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
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';
    selectedLang = isArabic ? 1 : 0;
    return Scaffold(
      body: BlocProvider(
        create: (context) => SettingBloc(),
        child: Stack(
          fit: StackFit.expand,
          children: [
            ListView(
              padding: EdgeInsets.all(14),
              physics: BouncingScrollPhysics(),
              children: [
                SizedBox(
                  height: 30,
                ),
                Padding(
                  padding: EdgeInsets.symmetric(vertical: 14),
                  child: Container(
                    height: 95,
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
                        InkWell(
                          onTap: () {
                            Navigator.of(context).pop();
                          },
                          child: SvgIcon(
                            isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
                            size: 34,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: DottedBorder(
                            borderType: BorderType.RRect,
                            color: AppColors.font,
                            padding: EdgeInsets.zero,
                            radius: Radius.circular(30),
                            strokeWidth: 2,
                            child: Container(
                              clipBehavior: Clip.hardEdge,
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(30),
                                color: AppColors.whiteColor,
                              ),
                              child: CircleAvatar(
                                backgroundColor: AppColors.homeBackGround,
                                child: SizedBox(
                                  height: 60,
                                  width: 60,
                                  child: CachedNetworkImage(
                                    imageUrl: currentUser.avatar!,
                                    fit: BoxFit.fill,
                                  ),
                                ),
                              ),
                            ),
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
                                // if (AppLoginType.type == AppLoginType.Business)
                                //   SvgIcon(
                                //     SvgIcons.businessLogo,
                                //     size: 24,
                                //   ),
                                if (AppLoginType.type == AppLoginType.Business)
                                  UserTypeContainer(isBusiness: true,)
                                else
                                  UserTypeContainer(isBusiness: false,),
                                Text(
                                  currentUser.name!,
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 16,
                                  ),
                                )
                              ],
                            ),
                            SizedBox(
                              height: 5,
                            ),
                            Padding(
                              padding: EdgeInsets.only(
                                  left:
                                      AppLoginType.type == AppLoginType.Business
                                          ? 5
                                          : 2),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        getTrans(LangKey.Following),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 10,
                                          color: AppColors.darkGrey,
                                        ),
                                      ),
                                      Text(
                                        currentUser.following_count.toString(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(
                                    width: 14,
                                  ),
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        getTrans(LangKey.Followers),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w400,
                                          fontSize: 10,
                                          color: AppColors.darkGrey,
                                        ),
                                      ),
                                      Text(
                                        currentUser.followers_count.toString(),
                                        style: TextStyle(
                                          fontWeight: FontWeight.w600,
                                          fontSize: 16,
                                        ),
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            )
                          ],
                        )
                      ],
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Text(
                        getTrans(LangKey.GeneralSettings),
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
                    child: BlocBuilder<SettingBloc, SettingState>(
                      builder: (context, state) {
                        return ListView.separated(
                          padding: EdgeInsets.symmetric(
                              horizontal: 14, vertical: 10),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          itemBuilder: (context, index) {
                            if (index == 0) {
                              return InkWell(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, Routes.profileInformation);
                                },
                                child: SettingButton(
                                    SvgIcons.profileInformations,
                                    getTrans(LangKey.ProfileInformations),
                                    isArabic),
                              );
                            } else if (index == 1) {
                              return InkWell(
                                onTap: () {
                                  Navigator.pushNamed(
                                      context, Routes.addressInformation);
                                },
                                child: SettingButton(
                                    SvgIcons.addressInformations,
                                    getTrans(LangKey.AddressInformations),
                                    isArabic),
                              );
                            } else if (index == 2) {
                              return InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(
                                        context, Routes.security);
                                  },
                                  child: SettingButton(SvgIcons.security,
                                      getTrans(LangKey.Security), isArabic));
                            } else if (index == 3) {
                              return InkWell(
                                onTap: () {
                                  BlocProvider.of<SettingBloc>(context)
                                      .add(getSubscriptionDetails(context));
                                },
                                child: SettingButton(
                                  SvgIcons.subscription,
                                  getTrans(LangKey.Subscription),
                                  isArabic,
                                  loading:
                                      state.detailsState == StateEnum.loading,
                                ),
                              );
                            } else {
                              return null;
                            }
                          },
                          separatorBuilder: (context, index) {
                            return Divider();
                          },
                          itemCount: 4,
                        );
                      },
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Text(
                        getTrans(LangKey.GeneralSettings),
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
                    child: ListView.separated(
                      padding:
                          EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemBuilder: (context, index) {
                        if (index == 0) {
                          return BlocBuilder<LocalBloc, ChangeLocalState>(
                            builder: (context, state) {
                              return InkWell(
                                onTap: () async {
                                  await ChangeLanguages(context);
                                  setState(() {});
                                },
                                child: SettingButton(
                                  SvgIcons.languages,
                                  getTrans(LangKey.Languages),
                                  isArabic,
                                  whithValue: true,
                                  value:
                                      selectedLang == 0 ? "English" : "العربية",
                                ),
                              );
                            },
                          );
                        } else if (index == 1) {
                          return InkWell(
                            onTap: () {
                              // Navigator.pushNamed(context, Routes.notifications);
                              NotificationSetting(context);
                            },
                            child: SettingButton(SvgIcons.notifications,
                                getTrans(LangKey.Notifications), isArabic),
                          );
                        } else if (index == 2) {
                          return InkWell(
                              onTap: () {
                                ContactUs(context);
                              },
                              child: SettingButton(SvgIcons.contactUs,
                                  getTrans(LangKey.ContactUs), isArabic));
                        } else if (index == 3) {
                          return InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                  context, Routes.privacyPolicy);
                            },
                            child: SettingButton(SvgIcons.privacyPolicy,
                                getTrans(LangKey.PrivacyPolicy), isArabic),
                          );
                        } else if (index == 4) {
                          return InkWell(
                            onTap: () {
                              Navigator.pushNamed(
                                  context, Routes.termsAndConditions);
                            },
                            child: SettingButton(SvgIcons.termsConditions,
                                getTrans(LangKey.TermsConditions), isArabic),
                          );
                        } else {
                          return null;
                        }
                      },
                      separatorBuilder: (context, index) {
                        return Divider();
                      },
                      itemCount: 5,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomeElevatedButton(
                          type: 4,
                          text: getTrans(LangKey.Logout),
                          color: AppColors.redColor.withOpacity(0.1),
                          fontColor: AppColors.orange,
                          onPressedFun: () {
                            LocalStorageService().logOut();
                            Navigator.pushNamedAndRemoveUntil(
                                context, Routes.start, (route) => false);
                          },
                        ),
                      )
                    ],
                  ),
                ),
                /*
                    SizedBox(
                      height: 75,
                    ),
                    */
              ],
            ),
            /*
                Positioned(
                  left: 0.7,
                  right: 0.7,
                  bottom: 1.5,
                  child: bottomNavigationBarWidget()
                )
                */
          ],
        ),
      ),
    );
  }

  Future<dynamic> ChangeLanguages(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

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
              child: BlocConsumer<LocalBloc, ChangeLocalState>(
                listener: (context, state) {
                  Navigator.of(context).pop();
                },
                builder: (context, state) {
                  return ListView(
                    physics: BouncingScrollPhysics(),
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    children: [
                      ButomModelSheetHeader(
                          context, getTrans(LangKey.ChangeLanguage)),
                      SizedBox(
                        height: 14,
                      ),
                      InkWell(
                        overlayColor:
                            MaterialStateProperty.all(AppColors.transparent),
                        onTap: () {
                          context
                              .read<LocalBloc>()
                              .add(ChangeLocalEvent('en', context));
                          selectedLang = state.locale == Locale('en') ? 0 : 1;
                          /*
                          setState(() {
                            selectedLang = 0;
                          });
                          Navigator.of(context).pop();
                          */
                        },
                        child: Row(
                          children: [
                            SvgIcon(
                              SvgIcons.langEn,
                              size: 30,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "English",
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 16,
                                color: AppColors.blackColor,
                              ),
                            ),
                            Spacer(),
                            Radio(
                              activeColor: AppColors.secondColor,
                              value: selectedLang == 0,
                              groupValue: true,
                              onChanged: ((value) {
                                context
                                    .read<LocalBloc>()
                                    .add(ChangeLocalEvent('en', context));
                                selectedLang =
                                    state.locale == Locale('en') ? 0 : 1;
                              }),
                            ),
                          ],
                        ),
                      ),
                      Divider(
                        thickness: 1,
                        height: 8,
                      ),
                      InkWell(
                        overlayColor:
                            MaterialStateProperty.all(AppColors.transparent),
                        onTap: () {
                          context
                              .read<LocalBloc>()
                              .add(ChangeLocalEvent('ar', context));
                          selectedLang = state.locale == Locale('en') ? 0 : 1;
                          /*
                          setState(() {
                            selectedLang = 1;
                          });
                          Navigator.of(context).pop();
                          */
                        },
                        child: Row(
                          children: [
                            SvgIcon(
                              SvgIcons.langAr,
                              size: 30,
                            ),
                            SizedBox(
                              width: 10,
                            ),
                            Text(
                              "العربية",
                              style: TextStyle(
                                fontWeight: FontWeight.w400,
                                fontSize: 16,
                                color: AppColors.blackColor,
                              ),
                            ),
                            Spacer(),
                            Radio(
                              activeColor: AppColors.secondColor,
                              value: selectedLang == 1,
                              groupValue: true,
                              onChanged: ((value) {
                                context
                                    .read<LocalBloc>()
                                    .add(ChangeLocalEvent('ar', context));
                                selectedLang =
                                    state.locale == Locale('en') ? 0 : 1;
                              }),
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
      },
    );
  }

  Future<dynamic> ContactUs(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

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
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              // height: 360,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: BlocBuilder<SettingBloc, SettingState>(
                builder: (context, state) {
                  return ListView(
                    physics: BouncingScrollPhysics(),
                    shrinkWrap: true,
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    children: [
                      ButomModelSheetHeader(
                          context, getTrans(LangKey.ContactUs)),
                      SizedBox(
                        height: 14,
                      ),
                      CustomTextFormField(
                        controller: controllerFullName,
                        labelText: getTrans(LangKey.FullName),
                        validatorFun: (p0) {
                          return _validate(state, "name");
                        },
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      CustomTextFormField(
                        controller: controllerPhoneNumber,
                        labelText: getTrans(LangKey.PhoneNumber),
                        validatorFun: (p0) {
                          return _validate(state, "phone_number");
                        },
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      CustomTextFormField(
                        controller: controllerEmailAddress,
                        labelText: getTrans(LangKey.EmailAddress),
                        textInputType: TextInputType.emailAddress,
                        validatorFun: (p0) {
                          return _validate(state, "email");
                        },
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      CustomTextFormField(
                        controller: controllerSubject,
                        labelText: getTrans(LangKey.Subject),
                        validatorFun: (p0) {
                          return _validate(state, "subject");
                        },
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      CustomTextFormField(
                        controller: controllerMessage,
                        labelText: getTrans(LangKey.Message),
                        validatorFun: (p0) {
                          return _validate(state, "message");
                        },
                        textInputType: TextInputType.multiline,
                        textInputAction: TextInputAction.newline,
                        maxLines: null,
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      Padding(
                        padding: EdgeInsets.symmetric(vertical: 14),
                        child: Row(
                          children: [
                            Expanded(
                              child: CustomeElevatedButton(
                                type: 3,
                                text: getTrans(LangKey.Send),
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
                                  ContactUsBodyModel body =
                                      ContactUsBodyModel();
                                  body.name = controllerFullName!.text;
                                  body.email = controllerEmailAddress!.text;
                                  body.phone_number =
                                      controllerPhoneNumber!.text;
                                  body.subject = controllerSubject!.text;
                                  body.message = controllerMessage!.text;
                                  BlocProvider.of<SettingBloc>(context)
                                      .add(SendContactUs(body, context));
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
            );
          },
        );
      },
    );
  }

  String? _validate(SettingState state, String field) {
    if (state.InvalidFields != null) if (state.InvalidFields!.invalid_fields
        .where((element) => element.field == field)
        .isNotEmpty) {
      return state.InvalidFields!.invalid_fields
          .firstWhere((element) => element.field == field)
          .message;
    }
    return null;
  }

  Future<dynamic> NotificationSetting(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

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
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              // height: 360,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: ListView(
                physics: BouncingScrollPhysics(),
                shrinkWrap: true,
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                children: [
                  ButomModelSheetHeader(
                      context, getTrans(LangKey.Notifications)),
                  SizedBox(
                    height: 14,
                  ),
                  Row(
                    children: [
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            getTrans(LangKey.General),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            "Dummy text must be here",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.darkGrey,
                            ),
                          ),
                        ],
                      ),
                      Spacer(),
                      FlutterSwitch(
                        toggleSize: 18,
                        padding: 2,
                        activeColor: AppColors.secondColor,
                        height: 25,
                        width: 40,
                        value: isChek,
                        onToggle: (value) {
                          setState(() {
                            isChek = value;
                          });
                        },
                      ),
                      /*Checkbox(
                        checkColor: AppColors.whiteColor,
                        fillColor: MaterialStateProperty.all(AppColors.font),
                        value: isChek,
                        onChanged: (value) {
                          setState(() {
                            isChek = value ?? false;
                          });
                        },
                      )
                      */
                    ],
                  ),
                  SizedBox(
                    height: 14,
                  ),
                  Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Row(
                      children: [
                        Expanded(
                          child: CustomeElevatedButton(
                            text: getTrans(LangKey.Change),
                            onPressedFun: () {
                              Navigator.of(context).pop();
                            },
                          ),
                        )
                      ],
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
}
