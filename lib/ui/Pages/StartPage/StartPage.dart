import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/StartPage/bloc/StartPage_blocs.dart';
import 'package:hashi/ui/Pages/StartPage/bloc/StartPage_states.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

import '../Payment/stripe_payment/PaymentManager.dart';

class Start extends StatefulWidget {
  const Start({super.key});

  @override
  State<Start> createState() => _StartState();
}

class _StartState extends State<Start> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Container(
              decoration: BoxDecoration(color: AppColors.whiteColor),
            ),
          ),
          BlocBuilder<StartPageBlocs, StartPageStates>(
            builder: (context, state) {
              return AnimatedContainer(
                duration: Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: EdgeInsets.only(bottom: state.animatePadding),
                child: Center(
                  child: Image.asset(
                    Assets.newHomeLogo,
                    width: 150.w,
                  ),
                ),
              );
            },
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.end,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Padding(
                padding: const EdgeInsets.all(24),
                child: Row(
                  children: [
                    Expanded(
                      child: CustomeElevatedButton(
                        text: getLang(context, LangKey.Login),
                        onPressedFun: () {
                          Navigator.pushNamed(context, Routes.signIn);
                        },
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                    child: Center(
                      child: InkWell(
                        onTap: () {
                          // PaymentManager.makePayment(context);
                          Navigator.pushNamed(context, Routes.signUpMain);
                        },
                        splashColor: AppColors.transparent,
                        highlightColor: AppColors.transparent,
                        child: Text(
                          getLang(
                            context,
                            LangKey.SignUp,
                          ),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: AppColors.secondColor,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(
                height: 48,
              )
            ],
          ),
        ],
      ),
    );
  }
}
