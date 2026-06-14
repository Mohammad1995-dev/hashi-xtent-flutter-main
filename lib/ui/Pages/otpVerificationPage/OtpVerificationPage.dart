// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/otpVerificationPage/bloc/OtpVerification_blocs.dart';
import 'package:hashi/ui/Pages/otpVerificationPage/bloc/OtpVerification_events.dart';
import 'package:hashi/ui/Pages/otpVerificationPage/bloc/OtpVerification_states.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class OTPVerification extends StatefulWidget {
  IntArguments arguments;
  OTPVerification({super.key, required this.arguments});

  @override
  State<OTPVerification> createState() => _OTPVerificationState();
}

class _OTPVerificationState extends State<OTPVerification> {
  TextEditingController? otp1 = TextEditingController(),
      otp2 = TextEditingController(),
      otp3 = TextEditingController(),
      otp4 = TextEditingController();
  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';

    print(MediaQuery.of(context).size.width);
    //var mdw = MediaQuery.of(context).size.width;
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
        create: (context) {
          return OtpVerificationBlocs(
              (widget.arguments.OTPType ?? 0) == 2 ? 80 : 285)
            ..add(Animate(0));
        },
        child: ListView(
          physics: BouncingScrollPhysics(),
          padding: EdgeInsets.symmetric(horizontal: 24),
          children: [
            Text(
              getTrans(LangKey.OTPVerification),
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: getTrans(LangKey.CodeSendToEmail),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                  TextSpan(
                    text: " ",
                  ),
                  TextSpan(
                    text: widget.arguments.email ?? '',
                    style: TextStyle(
                        color: AppColors.font,
                        fontSize: 16,
                        fontWeight: FontWeight.w400),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 24,
            ),
            BlocBuilder<OtpVerificationBlocs, OtpVerificationStates>(
              builder: (context, state) {
                return Directionality(
                  textDirection: TextDirection.ltr,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      CustomTextFormField(
                        type: 2,
                        controller: otp1,
                        labelText: "",
                        validatorFun: (p0) {
                          return "";
                        },
                      ),
                      CustomTextFormField(
                        type: 2,
                        controller: otp2,
                        labelText: "",
                        validatorFun: (p0) {
                          return "";
                        },
                      ),
                      CustomTextFormField(
                        type: 2,
                        controller: otp3,
                        labelText: "",
                        validatorFun: (p0) {
                          return "";
                        },
                      ),
                      CustomTextFormField(
                        type: 2,
                        controller: otp4,
                        labelText: "",
                        validatorFun: (p0) {
                          return "";
                        },
                      ),
                    ],
                  ),
                );
              },
            ),
            SizedBox(
              height: 24,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  getTrans(LangKey.DidnotReceiveCode),
                  style: TextStyle(
                      color: AppColors.blackColor,
                      fontSize: 14,
                      fontWeight: FontWeight.w400),
                ),
                InkWell(
                  onTap: () {},
                  splashColor: AppColors.transparent,
                  highlightColor: AppColors.transparent,
                  child: Text(
                    getTrans(LangKey.SendAgain),
                    style: TextStyle(
                        color: AppColors.font,
                        decoration: TextDecoration.underline,
                        fontSize: 14,
                        fontWeight: FontWeight.w400),
                  ),
                ),
              ],
            ),
            SizedBox(
              height: 48,
            ),
            BlocBuilder<OtpVerificationBlocs, OtpVerificationStates>(
              builder: (context, state) {
                return AnimatedContainer(
                  duration: Duration(
                    milliseconds: 200,
                  ),
                  height: state.animateHeight,
                );
              },
            ),
            BlocBuilder<OtpVerificationBlocs, OtpVerificationStates>(
              builder: (context, state) {
                return CustomeElevatedButton(
                  type: 3,
                  text: getTrans(LangKey.Confirm),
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
                    String code =
                        "${otp1!.text + otp2!.text + otp3!.text + otp4!.text}";
                    BlocProvider.of<OtpVerificationBlocs>(context).add(
                        SignUpConfirm(widget.arguments.OTPType ?? 0,
                            widget.arguments.Hash ?? '', code, context));
                  },
                );
              },
            )
          ],
        ),
      ),
    );
  }
}
