import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/FollowList/bloc/FollowList_bloc.dart';
import 'package:hashi/ui/Widgets/FollowList/bloc/FollowList_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

import '../user_type_container/user_type_widget.dart';
import 'bloc/FollowList_event.dart';

Future<dynamic> FollowList(
    BuildContext context, int userId, bool isFollowing, UserModel CurrentUser) {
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
              physics: ClampingScrollPhysics(),
              shrinkWrap: true,
              padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              children: [
                ButomModelSheetHeader(
                    context,
                    getLang(context,
                        isFollowing ? LangKey.Following : LangKey.Followers)),
                SizedBox(
                  height: 24,
                ),
                BlocProvider(
                  create: (context) => FollowListBloc()
                    ..add(getFollowList(context, isFollowing, 1, userId)),
                  child: BlocBuilder<FollowListBloc, FollowListState>(
                    builder: (context, state) {
                      if (state.currentState == StateEnum.loading)
                        return Center(
                          child: CircularProgressIndicator(
                            color: AppColors.font,
                          ),
                        );
                      else
                        return Visibility(
                          visible: (state.FollowList != null &&
                              state.FollowList!.length > 0),
                          child: ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return Row(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      clipBehavior: Clip.hardEdge,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(30),
                                      ),
                                      child: CircleAvatar(
                                        radius: 30,
                                        child: CachedNetworkImage(
                                          imageUrl:
                                              state.FollowList![index].avatar!,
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
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        InkWell(
                                          onTap: () {
                                            Navigator.pushNamed(
                                                context, Routes.profile,
                                                arguments: ProfileArguments(
                                                    userId: state
                                                        .FollowList![index]
                                                        .id!));
                                          },
                                          child: Row(
                                            children: [
                                              // salek
                                              // if (state.FollowList![index]
                                              //         .type ==
                                              //     UserType.Business)
                                              //   SvgIcon(
                                              //     SvgIcons.businessLogo,
                                              //     size: 24,
                                              //   ),
                                              SizedBox(
                                                width: 160,
                                                child: Text(
                                                  state.FollowList![index]
                                                          .name ??
                                                      '',
                                                  style: TextStyle(
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      fontSize: 16),
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                ),
                                              )
                                            ],
                                          ),
                                        ),
                                        if (state.FollowList![index]
                                            .type == UserType.Business)
                                          UserTypeContainer(isBusiness: true,)
                                        else
                                          UserTypeContainer(isBusiness: false,),
                                      ],
                                    ),
                                    Spacer(),
                                    if (!(state.FollowList![index].following ??
                                            false) &&
                                        CurrentUser.id !=
                                            state.FollowList![index].id)
                                      InkWell(
                                        onTap: () {
                                          BlocProvider.of<FollowListBloc>(
                                                  context)
                                              .add(Follow(
                                                  context,
                                                  state
                                                      .FollowList![index].id!));
                                        },
                                        child: Text(
                                          '+  ' +
                                              getLang(context, LangKey.Follow),
                                          style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.font,
                                              fontWeight: FontWeight.w600),
                                        ),
                                      ),
                                    if ((state.FollowList![index].following ??
                                            false) &&
                                        CurrentUser.id !=
                                            state.FollowList![index].id)
                                      InkWell(
                                        onTap: () {
                                          showAlertDialog(context,
                                              state.FollowList![index]);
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
                                              getLang(
                                                  context, LangKey.Following),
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
                              itemCount: state.FollowList!.length),
                        );
                    },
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

Future<dynamic> showAlertDialog(BuildContext context, UserModel user) {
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
        return ListView(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: 24),
          shrinkWrap: true,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.infoColored,
                  size: 60,
                ),
                SizedBox(
                  height: 14,
                ),
                Text(
                  getLang(context, LangKey.Alert),
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  getLang(context, LangKey.YoureAboutToUnfollowThisAccount),
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 18, color: AppColors.Grey),
                ),
                SizedBox(
                  height: 24,
                ),
                Row(
                  children: [
                    Expanded(
                      child: CustomeElevatedButton(
                        text: getLang(context, LangKey.Cancel),
                        vPadding: 14,
                        type: 3,
                        color: AppColors.whiteColor,
                        fontColor: AppColors.font,
                        onPressedFun: () {
                          Navigator.pop(context);
                        },
                      ),
                    ),
                    SizedBox(
                      width: 14,
                    ),
                    Expanded(
                      child: CustomeElevatedButton(
                        text: getLang(context, LangKey.Unfollow),
                        type: 4,
                        color: AppColors.redColor,
                        fontColor: AppColors.whiteColor,
                        onPressedFun: () {
                          Navigator.pop(context);

                          BlocProvider.of<FollowListBloc>(context)
                              .add(UnFollow(context, user.id!));
                        },
                      ),
                    )
                  ],
                )
              ],
            ),
          ],
        );
      });
}
