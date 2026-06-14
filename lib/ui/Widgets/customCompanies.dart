import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/ui/Widgets/user_type_container/user_type_widget.dart';

import '../../routes.dart';
import 'customStory.dart';

class CustomCompanies extends StatefulWidget {
  UserModel userModel;
  CustomCompanies({required this.userModel});

  @override
  State<CustomCompanies> createState() => CustomCompaniesState();
}

class CustomCompaniesState extends State<CustomCompanies> {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 130,
      width: 150,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.all(
          Radius.circular(10),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 0.1,
            offset: Offset(0, 0),
          )
        ],
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          InkWell(
            onTap: () {
              if ((widget.userModel.story_count ?? 0) > 0)
                Navigator.pushNamed(
                  context,
                  Routes.storyDetails,
                  arguments: FileArguments(
                    pickedFile: null,
                    Info: null,
                    userId: widget.userModel.id, // 44,
                  ),
                );
            },
            child: CustomStory(
              removeAddIcon: true,
              isPosts: true,
              isProfile: true,
              onTapIcon: () {},
              user: widget.userModel,
            ),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              (widget.userModel.name!.length > 15)
                  ? Container(
                      width: 100,
                      child: Text(
                        widget.userModel.name!,
                        style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                            overflow: TextOverflow.ellipsis),
                      ),
                    )
                  : Text(
                      widget.userModel.name!,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          overflow: TextOverflow.ellipsis),
                    ),
              if (widget.userModel.type == UserType.Business)
                UserTypeContainer(isBusiness: true,)
              else
                UserTypeContainer(isBusiness: false,),
            ],
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                widget.userModel.followers_count.toString() +
                    ' ' +
                    getLang(context, LangKey.Followers),
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              )
            ],
          ),
        ],
      ),
    );
  }
}
