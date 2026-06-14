import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_blocs.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_events.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_states.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  TextEditingController? emailController = new TextEditingController(text: "");
  TextEditingController? passwordController =
      new TextEditingController(text: "");
  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    //LocalStorageService().language = 'en';
    //LocalStorageService().language = 'ar';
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
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: ListView(
                  physics: BouncingScrollPhysics(),
                  padding: EdgeInsets.symmetric(horizontal: 24),
                  children: [
                    Text(
                      getTrans(LangKey.WelcomeToHashiApp),
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                    ),
                    Text(
                      getTrans(LangKey.SignIn),
                      style:
                          TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                    ),
                    SizedBox(
                      height: 24,
                    ),
                    BlocBuilder<SignInBlocs, SignInStates>(
                      builder: (context, state) {
                        return Column(
                          children: [
                            CustomTextFormField(
                              controller: emailController,
                              textInputType: TextInputType.emailAddress,
                              labelText: getTrans(LangKey.EmailAddress),
                              validatorFun: (p0) {
                                return _validate(state, 'email');
                              },
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: passwordController,
                              labelText: getTrans(LangKey.Password),
                              isPassword: true,
                              validatorFun: (p0) {
                                return _validate(state, 'password');
                              },
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.end,
                              children: [
                                InkWell(
                                  onTap: () {
                                    Navigator.pushNamed(
                                        context, Routes.forgetPassword);
                                  },
                                  splashColor: AppColors.transparent,
                                  overlayColor: MaterialStateProperty.all(
                                      AppColors.transparent),
                                  child: Text(
                                    getTrans(LangKey.ForgetPassword) +
                                        (isArabic ? "؟" : "?"),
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
                            AnimatedContainer(
                              duration: Duration(
                                milliseconds: 200,
                              ),
                              height: state.animateHeight,
                            ),
                          ],
                        );
                      },
                    ),
                    BlocBuilder<SignInBlocs, SignInStates>(
                      builder: (context, state) {
                        return Row(
                          children: [
                            Expanded(
                              child: CustomeElevatedButton(
                                //enable: !state.loading,
                                type: 3,
                                text: getTrans(LangKey.Login),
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
                                  if (state.currentState == StateEnum.loading)
                                    return;
                                  FocusScope.of(context).unfocus();

                                  BlocProvider.of<SignInBlocs>(context).add(
                                      SignInEvent(emailController!.text,
                                          passwordController!.text, context));
                                  /*LocalStorageService().loginType =
                                                  AppLoginType.Business;
                                              AppLoginType.type = AppLoginType.Business;
                                              Navigator.pushNamed(context, Routes.mainPage);
                                            */
                                },
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    SizedBox(
                      height: 150,
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          getTrans(LangKey.OrLoginWith),
                          style: TextStyle(
                              fontSize: 14, fontWeight: FontWeight.w400),
                        ),
                        SizedBox(
                          height: 24,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            InkWell(
                              onTap: () {
                                FocusScope.of(context).unfocus();

                                BlocProvider.of<SignInBlocs>(context)
                                    .add(signInWithFacebook(context));
                              },
                              overlayColor: MaterialStateProperty.all(
                                  AppColors.transparent),
                              child: Container(
                                width: 50,
                                height: 50,
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    width: 1,
                                    color: AppColors.lightGrey,
                                  ),
                                ),
                                child: Image.asset(Assets.facebook),
                              ),
                            ),
                            SizedBox(
                              width: 30,
                            ),
                            InkWell(
                              onTap: () {
                                FocusScope.of(context).unfocus();

                                BlocProvider.of<SignInBlocs>(context)
                                    .add(signInWithGmail(context));
                              },
                              overlayColor: MaterialStateProperty.all(
                                  AppColors.transparent),
                              child: Container(
                                width: 50,
                                height: 50,
                                padding: EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(25),
                                  border: Border.all(
                                    width: 1,
                                    color: AppColors.lightGrey,
                                  ),
                                ),
                                child: Image.asset(Assets.google),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 24,
                        ),
                      ],
                    )
                  ],
                ),
              ),
            ],
          ),
          BlocBuilder<SignInBlocs, SignInStates>(
            builder: (context, state) {
              return Visibility(
                visible: state.loading,
                child: Container(
                  height: MediaQuery.of(context).size.height,
                  width: MediaQuery.of(context).size.width,
                  color: AppColors.whiteColor.withOpacity(0.5),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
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
                ),
              );
            },
          )
        ],
      ),
    );
  }

  String? _validate(SignInStates state, String field) {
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
