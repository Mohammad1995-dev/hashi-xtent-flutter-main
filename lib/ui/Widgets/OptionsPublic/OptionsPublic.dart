import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/bloc/OptionsPublic_bloc.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/bloc/OptionsPublic_event.dart';
import 'package:hashi/ui/Widgets/Report/Report.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

import 'bloc/OptionsPublic_state.dart';

Future<dynamic> optionsPuplic(BuildContext context, UserModel CurrentUser,
    MediaModel media, String mediaType , bool isHomePost) {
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
          return BlocProvider(
            create: (context) => OptionsPublicBloc(),
            child: BlocBuilder<OptionsPublicBloc, OptionsPublicState>(
              builder: (context, state) {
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
                      ButomModelSheetHeader(context, getTrans(LangKey.Options)),
                      SizedBox(
                        height: 8,
                      ),
                      InkWell(
                        overlayColor:
                            MaterialStateProperty.all(AppColors.transparent),
                        onTap: () {
                          Navigator.of(context).pop();
                          reportTypes(context, media);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SvgIcon(
                                SvgIcons.speaker,
                                size: 24,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                getTrans(LangKey.Report),
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                  color: AppColors.blackColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if(isHomePost == false)...[
                      Divider(
                        thickness: 1,
                      ),
                      InkWell(
                        overlayColor:
                            MaterialStateProperty.all(AppColors.transparent),
                        onTap: () {
                          if (media.user!.following!) {
                            BlocProvider.of<OptionsPublicBloc>(context)
                                .add(UnFollow(context, media.user!.id!));
                            media.user!.following = false;
                          } else {
                            BlocProvider.of<OptionsPublicBloc>(context)
                                .add(Follow(context, media.user!.id!));
                            media.user!.following = true;
                          }
                          Navigator.pop(context);
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SvgIcon(
                                media.user!.following!
                                    ? SvgIcons.unfollow
                                    : SvgIcons.follow,
                                size: 24,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                media.user!.following!
                                    ? getTrans(LangKey.Unfollow)
                                    : getTrans(LangKey.Follow),
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                  color: AppColors.blackColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      ],
                      Divider(
                        thickness: 1,
                      ),
                      InkWell(
                        overlayColor:
                            MaterialStateProperty.all(AppColors.transparent),
                        onTap: () {
                          Navigator.pushNamed(context, Routes.profile,
                              arguments:
                                  ProfileArguments(userId: media.user!.id!));
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          child: Row(
                            children: [
                              SvgIcon(
                                SvgIcons.viewProfile,
                                size: 24,
                              ),
                              SizedBox(
                                width: 10,
                              ),
                              Text(
                                getTrans(LangKey.ViewProfile),
                                style: TextStyle(
                                  fontWeight: FontWeight.w400,
                                  fontSize: 16,
                                  color: AppColors.blackColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          );
        },
      );
    },
  );
}
