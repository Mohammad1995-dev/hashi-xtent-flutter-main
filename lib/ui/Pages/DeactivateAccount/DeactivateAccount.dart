import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class DeactivateAccount extends StatelessWidget {
  const DeactivateAccount({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.homeBackGround,
      body: Stack(
        children: [
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 14),
              height: 335,
              decoration: BoxDecoration(
                color: AppColors.whiteColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(10),
                  topRight: Radius.circular(10),
                ),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 60,
                    width: 60,
                    child: Image.asset(
                      Assets.checkOk,
                      fit: BoxFit.cover,
                    ),
                  ),
                  SizedBox(
                    height: 14,
                  ),
                  Text(
                    getLang(context, LangKey.DeactivatedSuccessfully),
                    style: TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(
                    height: 14,
                  ),
                  Column(
                    children: [
                      Text(
                        getLang(context, LangKey.YourAccountHasBeenDeactivated),
                        style: TextStyle(fontSize: 18, color: AppColors.Grey),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomeElevatedButton(
                          type: 3,
                          text: getLang(context, LangKey.BackToLogin),
                          color: AppColors.whiteColor,
                          fontColor: AppColors.font,
                          onPressedFun: () {
                            Navigator.pushNamedAndRemoveUntil(
                                context, Routes.start, (route) => false);
                          },
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          )
        ],
      ),
    );
  }
}
