import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Notifications/bloc/notifications_bloc.dart';
import 'package:hashi/ui/Pages/Notifications/bloc/notifications_event.dart';
import 'package:hashi/ui/Pages/Notifications/bloc/notifications_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class Notifications extends StatefulWidget {
  const Notifications({super.key});

  @override
  State<Notifications> createState() => _NotificationsState();
}

class _NotificationsState extends State<Notifications> {

  @override
  void initState() {
    super.initState();

    // salek statusBar color
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      // statusBarColor: AppColors.appBarColorDark,
      statusBarIconBrightness: Brightness.dark,
    ));
  }

  /*Container bottomNavigationBarWidget() {
    return Container(
      margin: EdgeInsets.only(left: 14, right: 14, bottom: 14),
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withOpacity(0.15),
            blurRadius: 2,
            spreadRadius: 1,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, Routes.mainPage);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.home,
                  size: 24,
                ),
                Text(
                  getLang(context, LangKey.Home),
                  style: TextStyle(fontSize: 12, color: AppColors.Grey),
                )
              ],
            ),
          ),
          InkWell(
            onTap: () {},
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.notiColored,
                  size: 24,
                ),
                Text(
                  getLang(context, LangKey.Notifications),
                  style: TextStyle(fontSize: 12, color: AppColors.font),
                )
              ],
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, Routes.profile,
                  arguments: ProfileArguments(MyProfile: true));
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.profile,
                  size: 24,
                ),
                Text(
                  getLang(context, LangKey.Profile),
                  style: TextStyle(fontSize: 12, color: AppColors.Grey),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }
*/
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          BlocProvider(
            create: (context) =>
                NotificationsBloc()..add(getNotifications(context)),
            child: Padding(
              padding: const EdgeInsets.only(top: 40),
              child: BlocBuilder<NotificationsBloc, NotificationsState>(
                builder: (context, state) {
                  if (state.currentState == StateEnum.loading) {
                    return Container(
                      width: double.infinity,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            height: 50,
                            width: 50,
                            child: CircularProgressIndicator(
                              color: AppColors.font,
                              strokeWidth: 3,
                            ),
                          ),
                        ],
                      ),
                    );
                  } else if (state.currentState == StateEnum.Success) {
                    return ListView.separated(
                      padding: EdgeInsets.only(
                          top: 100, left: 14, right: 14, bottom: 100),
                      itemBuilder: (context, index) {
                        return InkWell(
                          onTap: () {
                            if (state.notifications[index].FROM_USER_ID != '') {
                              Navigator.pushNamed(
                                context,
                                Routes.profile,
                                arguments: ProfileArguments(
                                  userId: int.parse(
                                      state.notifications[index].FROM_USER_ID!),
                                ),
                              );
                            }
                          },
                          child:
                              NotificationWidget(1, state.notifications[index]),
                        );
                      },
                      separatorBuilder: (context, index) {
                        return SizedBox(
                          height: 14,
                        );
                      },
                      itemCount: state.notifications.length,
                    );
                  } else {
                    return Container();
                  }
                },
              ),
            ),
          ),
          SizedBox(
            height: 133,
            child: Container(
              color: AppColors.homeBackGround,
              child: Column(
                children: [
                  SizedBox(
                    height: 55,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: NotificationPageHeader(
                        context, getLang(context, LangKey.Notifications),
                        fontSize: 16, padding: 20),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
