import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/PrivacyPolicy/bloc/priacy_polisy_bloc.dart';
import 'package:hashi/ui/Pages/PrivacyPolicy/bloc/priacy_polisy_event.dart';
import 'package:hashi/ui/Pages/PrivacyPolicy/bloc/priacy_polisy_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PrivacyPolicy extends StatefulWidget {
  const PrivacyPolicy({super.key});

  @override
  State<PrivacyPolicy> createState() => _PrivacyPolicyState();
}

class _PrivacyPolicyState extends State<PrivacyPolicy> {
  double animateHeight = 450;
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
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    padding = padding ?? MediaQuery.of(context).size.width - 80;
    return Scaffold(
      body: BlocProvider(
        create: (context) => PrivacyPolisyBlocs()..add(getPrivacy()),
        child: Stack(
          children: [
            ListView(
              padding: EdgeInsets.symmetric(horizontal: 14),
              physics: BouncingScrollPhysics(),
              children: [
                SizedBox(
                  height: 135,
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.all(14),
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
                    child: BlocBuilder<PrivacyPolisyBlocs, PriacyPolisyStates>(
                        builder: (context, state) {
                      if (state.currentState == StateEnum.loading) {
                        return Container(
                          width: 300,
                          height: MediaQuery.of(context).size.height - 180,
                          child: Center(
                              child: CircularProgressIndicator(
                            color: AppColors.font,
                          )),
                        );
                      } else if (state.currentState == StateEnum.Success)
                        return SizedBox(
                          width: 300,
                          height: MediaQuery.of(context).size.height - 180,
                          child: WebViewWidget(
                            controller: state.webViewController!,
                          ),
                        );
                      else
                        return Container();
                    }),
                    /*child: Text(
                          "It is a long established fact that a reader will be distracted by the readable content of a page when looking at its layout. The point of using Lorem Ipsum is that it has a more-or-less normal distribution of letters, as opposed to using 'Content here, content here', making it look like readable English. Many desktop publishing packages and web page editors now use Lorem Ipsum as their default model text, and a search for 'lorem ipsum' will uncover many web sites still in their infancy. Various versions have evolved over the years, sometimes by accident, sometimes on purpose (injected humour and the like).",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      */
                  ),
                ),
              ],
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
                    AnimatedContainer(
                      duration: Duration(milliseconds: 300),
                      height: animateHeight,
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: SettingSubPageHeader(
                          context, getTrans(LangKey.PrivacyPolicy),
                          fontSize: size, padding: padding ?? 0),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
