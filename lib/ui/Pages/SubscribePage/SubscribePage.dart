import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SubscribePage/bloc/subscribe_bloc.dart';
import 'package:hashi/ui/Pages/SubscribePage/bloc/subscribe_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SubscribePage extends StatefulWidget {
  const SubscribePage({super.key});

  @override
  State<SubscribePage> createState() => _SubscribePageState();
}

class _SubscribePageState extends State<SubscribePage> {
  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';

    return Scaffold(
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: SvgIcon(
            isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
            size: 34,
          ),
        ),
      ),
      body: BlocProvider(
        create: (context) => SubscribeBloc()..add(GetPackagesEvent()),
        child: BlocBuilder<SubscribeBloc, SubscribeState>(
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      Text(
                        getTrans(LangKey.Subscribe),
                        style: TextStyle(
                            fontSize: 30, fontWeight: FontWeight.w700),
                      ),
                      Text(
                        getTrans(LangKey.SelectTypeSubscribtion),
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.w400),
                      ),
                      SizedBox(
                        height: 24,
                      ),
                      Visibility(
                        visible: state.currentState == StateEnum.loading,
                        child: Container(
                          height: MediaQuery.of(context).size.height / 2,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              SizedBox(
                                height: 40,
                                width: 40,
                                child: CircularProgressIndicator(
                                  color: AppColors.font,
                                  strokeWidth: 3,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      if (state.currentState == StateEnum.Success)
                        Visibility(
                          visible: state.currentState == StateEnum.Success,
                          child: ListView.separated(
                              shrinkWrap: true,
                              physics: NeverScrollableScrollPhysics(),
                              itemBuilder: (context, index) {
                                return Container(
                                  height: 182,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(3),
                                    border: Border.all(
                                      color: AppColors.lightGrey,
                                    ),
                                  ),
                                  child: Stack(
                                    children: [
                                      Positioned(
                                        left: isArabic ? 24 : null,
                                        right: isArabic ? null : 24,
                                        bottom: 24,
                                        height: 75,
                                        child: Column(
                                          children: [
                                            Text(
                                              state.packages![index]!.price
                                                  .toString(),
                                              style: TextStyle(
                                                color: AppColors.font,
                                                fontSize: 24,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            Text(
                                              "USD",
                                              style: TextStyle(
                                                color: AppColors.font,
                                                fontSize: 24,
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        right: isArabic ? 24 : null,
                                        left: isArabic ? null : 24,
                                        top: 24,
                                        height: 182,
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              state.packages![index]!.title
                                                  .toString(),
                                              style: TextStyle(
                                                fontSize: 18,
                                                fontWeight: FontWeight.w700,
                                              ),
                                            ),
                                            SizedBox(
                                              height: isArabic ? 10 : 12,
                                            ),
                                            Column(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.spaceEvenly,
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: List.generate(
                                                state.packages![index]!.arr!
                                                    .length,
                                                (i) => Feature(state
                                                    .packages![index]!.arr![i]),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              separatorBuilder: (context, index) {
                                return SizedBox(height: 15);
                              },
                              itemCount: state.packages!.length),
                        ),
                      SizedBox(
                        height: 24,
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomeElevatedButton(
                          text: getTrans(LangKey.Next),
                          onPressedFun: () {
                            Navigator.pushNamed(context, Routes.payment,
                                arguments: PaymentArguments(
                                    package: state.packages![0]));
                          },
                        ),
                      ),
                    ],
                  ),
                )
              ],
            );
          },
        ),
      ),
    );
  }
}
