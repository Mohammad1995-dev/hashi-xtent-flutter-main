import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/ForgetPasswordPage/bloc/ForgetPassword_blocs.dart';
import 'package:hashi/ui/Pages/ForgetPasswordPage/bloc/ForgetPassword_events.dart';
import 'package:hashi/ui/Pages/ForgetPasswordPage/bloc/ForgetPassword_states.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class ForgetPassword extends StatefulWidget {
  const ForgetPassword({super.key});

  @override
  State<ForgetPassword> createState() => _ForgetPasswordState();
}

class _ForgetPasswordState extends State<ForgetPassword> {
  TextEditingController? emailController = new TextEditingController(text: "");
  TextEditingController? passwordController =
      new TextEditingController(text: "");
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
        create: (context) => ForgetPasswordBlocs()..add(Animate()),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Text(
                    getTrans(LangKey.ForgetPassword),
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    getTrans(LangKey.PleaseEnterYourEmail),
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  BlocBuilder<ForgetPasswordBlocs, ForgetPasswordStates>(
                    builder: (context, state) {
                      return CustomTextFormField(
                        controller: emailController,
                        labelText: getTrans(LangKey.EmailAddress),
                        validatorFun: (p0) {
                          return _validate(state, 'email');
                        },
                      );
                    },
                  ),
                ],
              ),
            ),
            BlocBuilder<ForgetPasswordBlocs, ForgetPasswordStates>(
              builder: (context, state) {
                return Padding(
                  padding: const EdgeInsets.all(24),
                  child: Row(
                    children: [
                      Expanded(
                        child: CustomeElevatedButton(
                          type: 3,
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
                          text: getTrans(LangKey.SendCode),
                          onPressedFun: () {
                            if (state.currentState == StateEnum.loading) return;
                            BlocProvider.of<ForgetPasswordBlocs>(context).add(
                                SetEmailEvent(emailController!.text, context));
                            /* Navigator.pushNamed(
                              context,
                              Routes.otpVerification,
                              arguments: IntArguments(
                                OTPType: 3,
                              ),
                            );*/
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            BlocBuilder<ForgetPasswordBlocs, ForgetPasswordStates>(
              builder: (context, state) {
                return AnimatedContainer(
                  duration: Duration(
                    milliseconds: 200,
                  ),
                  height: state.animateHeight,
                );
              },
            )
          ],
        ),
      ),
    );
  }

  String? _validate(ForgetPasswordStates state, String field) {
    if (state.InvalidFields != null) if (state.InvalidFields!.invalid_fields
        .where((element) => element.field == field)
        .isNotEmpty) {
      return state.InvalidFields!.invalid_fields
          .firstWhere((element) => element.field == field)
          .message;
    }
    return null;
  }
}
