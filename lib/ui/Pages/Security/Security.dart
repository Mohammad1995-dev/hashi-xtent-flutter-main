import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/UpdatePassword/model/UpdatePassBody_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/Security/bloc/security_bloc.dart';
import 'package:hashi/ui/Pages/Security/bloc/security_event.dart';
import 'package:hashi/ui/Pages/Security/bloc/security_state.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class Security extends StatefulWidget {
  const Security({super.key});

  @override
  State<Security> createState() => _SecurityState();
}

class _SecurityState extends State<Security> {
  TextEditingController? currentPasswordController =
      new TextEditingController(text: "");
  TextEditingController? newPasswordController =
      new TextEditingController(text: "");
  TextEditingController? newPasswordConirmController =
      new TextEditingController(text: "");
  double animateHeight = 260;
  double size = 10;
  double? padding;
  bool currentPassShow = false;
  bool newPassShow = false;
  bool repPassShow = false;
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
      body: Stack(
        children: [
          BlocProvider(
            create: (context) => SecurityBloc(),
            child: BlocBuilder<SecurityBloc, SecurityState>(
              builder: (context, state) {
                return ListView(
                  padding: EdgeInsets.symmetric(horizontal: 14),
                  physics: BouncingScrollPhysics(),
                  children: [
                    SizedBox(
                      height: 135,
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            getTrans(LangKey.CurrentPassword),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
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
                        child: ListView(
                          padding: EdgeInsets.all(14),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: [
                            CustomTextFormField(
                              controller: currentPasswordController,
                              labelText: getTrans(LangKey.OldPassword),
                              validatorFun: (p0) {
                                return _validate(state, "current_password");
                              },
                              isPassword: !currentPassShow,
                              suffixIcon: InkWell(
                                onTap: () {},
                                child: IconButton(
                                  splashColor: AppColors.transparent,
                                  onPressed: () {
                                    setState(() {
                                      currentPassShow = !currentPassShow;
                                    });
                                  },
                                  icon: SvgIcon(
                                    currentPassShow
                                        ? SvgIcons.seen
                                        : SvgIcons.eyeDisable,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        children: [
                          Text(
                            getTrans(LangKey.ChangePassword),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: Container(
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
                        child: ListView(
                          padding: EdgeInsets.all(14),
                          shrinkWrap: true,
                          physics: NeverScrollableScrollPhysics(),
                          children: [
                            CustomTextFormField(
                              controller: newPasswordController,
                              labelText: getTrans(LangKey.NewPassword),
                              validatorFun: (p0) {
                                return _validate(state, "new_password");
                              },
                              isPassword: !newPassShow,
                              suffixIcon: InkWell(
                                onTap: () {},
                                child: IconButton(
                                  splashColor: AppColors.transparent,
                                  onPressed: () {
                                    setState(() {
                                      newPassShow = !newPassShow;
                                    });
                                  },
                                  icon: SvgIcon(
                                    newPassShow
                                        ? SvgIcons.seen
                                        : SvgIcons.eyeDisable,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(
                              height: 14,
                            ),
                            CustomTextFormField(
                              controller: newPasswordConirmController,
                              labelText: getTrans(LangKey.ReTypePassword),
                              validatorFun: (p0) {
                                return _validate(
                                    state, "new_password_confirmation");
                              },
                              isPassword: !repPassShow,
                              suffixIcon: InkWell(
                                onTap: () {
                                  setState(() {
                                    repPassShow = !repPassShow;
                                  });
                                },
                                child: IconButton(
                                  splashColor: AppColors.transparent,
                                  onPressed: () {},
                                  icon: SvgIcon(
                                    repPassShow
                                        ? SvgIcons.seen
                                        : SvgIcons.eyeDisable,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(height: MediaQuery.of(context).size.height - 570),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Expanded(
                            child: CustomeElevatedButton(
                              type: 3,
                              text: getTrans(LangKey.UpdatePassword),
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
                                UpdatePassBodyModel body =
                                    UpdatePassBodyModel();
                                body.current_password =
                                    currentPasswordController!.text;
                                body.new_password = newPasswordController!.text;
                                body.new_password_confirmation =
                                    newPasswordConirmController!.text;
                                BlocProvider.of<SecurityBloc>(context)
                                    .add(UpdatePass(body, context));
                              },
                            ),
                          )
                        ],
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
          /*
          Column(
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
                child: SettingSubPageHeader(context, "Security",
                    fontSize: size, padding: padding ?? 0),
              ),
            ],
          ),
          */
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
                        context, getTrans(LangKey.Security),
                        fontSize: size, padding: padding ?? 0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String? _validate(SecurityState state, String field) {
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
