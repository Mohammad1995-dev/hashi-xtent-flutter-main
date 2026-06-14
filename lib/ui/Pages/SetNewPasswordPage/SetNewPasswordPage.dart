// ignore_for_file: must_be_immutable

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/SetNewPassword/model/NewPassBody_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SetNewPasswordPage/bloc/SetNewPassword_blocs.dart';
import 'package:hashi/ui/Pages/SetNewPasswordPage/bloc/SetNewPassword_events.dart';
import 'package:hashi/ui/Pages/SetNewPasswordPage/bloc/SetNewPassword_states.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SetNewPassword extends StatefulWidget {
  SetNewPasswordArguments arguments;

  SetNewPassword({super.key, required this.arguments});

  @override
  State<SetNewPassword> createState() => _SetNewPasswordState();
}

class _SetNewPasswordState extends State<SetNewPassword> {
  TextEditingController? passwordController =
      new TextEditingController(text: "");
  TextEditingController? rePasswordController =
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
        create: (context) => SetNewPasswordBlocs()..add(Animate()),
        child: Column(
          children: [
            Expanded(
              child: ListView(
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24),
                children: [
                  Text(
                    getTrans(LangKey.SetNewPassword),
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                  ),
                  /*
                  Text(
                    getTrans(LangKey.PleaseEnterYourEmail),
                    style: TextStyle(
                        fontSize: 16,
                        fontFamily: AppFonts.OpenSans,
                        fontWeight: FontWeight.w400),
                  ),
                  */
                  SizedBox(
                    height: 24,
                  ),
                  BlocBuilder<SetNewPasswordBlocs, SetNewPasswordStates>(
                    builder: (context, state) {
                      return Column(
                        children: [
                          CustomTextFormField(
                            controller: passwordController,
                            labelText: getTrans(LangKey.NewPassword),
                            isPassword: true,
                            suffixIcon: InkWell(
                              onTap: () {},
                              child: IconButton(
                                splashColor: AppColors.transparent,
                                onPressed: () {},
                                icon: SvgIcon(
                                  SvgIcons.seen,
                                  size: 18,
                                ),
                              ),
                            ),
                            validatorFun: (p0) {
                              return _validate(state, 'password');
                            },
                          ),
                          SizedBox(
                            height: 14,
                          ),
                          CustomTextFormField(
                            controller: rePasswordController,
                            labelText: getTrans(LangKey.ReTypePassword),
                            isPassword: true,
                            suffixIcon: InkWell(
                              onTap: () {},
                              child: IconButton(
                                splashColor: AppColors.transparent,
                                onPressed: () {},
                                icon: SvgIcon(
                                  SvgIcons.seen,
                                  size: 18,
                                ),
                              ),
                            ),
                            validatorFun: (p0) {
                              return _validate(state, 'password_confirmation');
                            },
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),
            ),
            BlocBuilder<SetNewPasswordBlocs, SetNewPasswordStates>(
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
                          text: getTrans(LangKey.ChangePassword),
                          onPressedFun: () {
                            if (state.currentState == StateEnum.loading) return;
                            NewPassBody_model body_model = NewPassBody_model();
                            body_model.hash = widget.arguments.Hash;
                            body_model.code = widget.arguments.code;
                            body_model.password = passwordController!.text;
                            body_model.password_confirmation =
                                rePasswordController!.text;
                            BlocProvider.of<SetNewPasswordBlocs>(context)
                                .add(setNewPassEvent(body_model, context));
                            // Navigator.pushNamed(context, Routes.signIn);
                          },
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
            BlocBuilder<SetNewPasswordBlocs, SetNewPasswordStates>(
              builder: (context, state) {
                return AnimatedContainer(
                  duration: Duration(
                    milliseconds: 200,
                  ),
                  height: state.animateHeight,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  String? _validate(SetNewPasswordStates state, String field) {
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
