import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/SignUp/model/SignUp_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_blocs.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_states.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SignUpPersonal extends StatefulWidget {
  const SignUpPersonal({super.key});

  @override
  State<SignUpPersonal> createState() => _SignUpPersonalState();
}

class _SignUpPersonalState extends State<SignUpPersonal> {
  TextEditingController? controllerName = new TextEditingController(text: "");
  TextEditingController? controllerEmail = new TextEditingController(text: "");
  TextEditingController? controllerPass = new TextEditingController(text: "");
  TextEditingController? controllerRePass = new TextEditingController(text: "");
  TextEditingController? controllerMob = new TextEditingController(text: "");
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
        create: (context) =>
            SignUpPersonalBlocs()..add(Animate3(0, 0, 30, 16, FontWeight.w400)),
        child: Stack(
          children: [
            BlocBuilder<SignUpPersonalBlocs, SignUpPersonalStates>(
              builder: (context, state) {
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        physics: BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: Duration(milliseconds: 400),
                            style: TextStyle(
                              fontSize: state.animateFontSize2,
                              color: AppColors.blackColor,
                              fontWeight: state.animateFontWeight,
                            ),
                            child: Text(
                              getTrans(LangKey.SignUp),
                            ),
                          ),
                          AnimatedContainer(
                            duration: Duration(milliseconds: 400),
                            height: state.animateHeight,
                          ),
                          Row(
                            children: [
                              AnimatedContainer(
                                duration: Duration(milliseconds: 400),
                                width: state.animateWidth,
                              ),
                              AnimatedDefaultTextStyle(
                                duration: Duration(milliseconds: 400),
                                style: TextStyle(
                                  fontSize: state.animateFontSize1,
                                  color: AppColors.blackColor,
                                  fontWeight: FontWeight.w700,
                                ),
                                child: Text(
                                  getTrans(LangKey.Personal),
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 32,
                          ),
                          CustomTextFormField(
                              controller: controllerName,
                              labelText: getTrans(LangKey.FullName),
                              validatorFun: (p0) {
                                return _validate(state, "name");
                              }),
                          SizedBox(
                            height: 14,
                          ),
                          CustomTextFormField(
                            controller: controllerEmail,
                            labelText: getTrans(LangKey.Email),
                            validatorFun: (p0) {
                              return _validate(state, "email");
                            },
                            textInputType: TextInputType.emailAddress,
                          ),
                          SizedBox(
                            height: 14,
                          ),
                          CustomTextFormField(
                              controller: controllerPass,
                              labelText: getTrans(LangKey.Password),
                              validatorFun: (p0) {
                                return _validate(state, "password");
                              },
                              isPassword: true),
                          SizedBox(
                            height: 14,
                          ),
                          CustomTextFormField(
                            controller: controllerRePass,
                            labelText: getTrans(LangKey.ReTypePassword),
                            validatorFun: (p0) {
                              return _validate(state, "password_confirmation");
                            },
                            isPassword: true,
                          ),
                          SizedBox(
                            height: 14,
                          ),
                          CustomTextFormField(
                            controller: controllerMob,
                            labelText: getTrans(LangKey.MobileNumber),
                            validatorFun: (p0) {
                              return _validate(state, "phone_number");
                            },
                            textInputType: TextInputType.phone,
                          ),
                          SizedBox(
                            height: 24,
                          ),
                          CustomeElevatedButton(
                            type: 3,
                            text: getTrans(LangKey.Next),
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
                              if (state.currentState == StateEnum.loading) {
                                return;
                              }
                              FocusScope.of(context).unfocus();

                              SignUpBodyModel signUpBodyModel =
                                  SignUpBodyModel();
                              signUpBodyModel.type = UserType.personal;
                              signUpBodyModel.locale =
                                  LocalStorageService().language ?? 'en';
                              signUpBodyModel.name = controllerName!.text;
                              signUpBodyModel.email =
                                  controllerEmail!.text.trim();
                              signUpBodyModel.password = controllerPass!.text;
                              signUpBodyModel.password_confirmation =
                                  controllerRePass!.text;
                              signUpBodyModel.phone_number =
                                  controllerMob!.text;
                              BlocProvider.of<SignUpPersonalBlocs>(context)
                                  .add(SignUp(signUpBodyModel, context));
                            },
                          ),
                          SizedBox(
                            height: 24,
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                getTrans(LangKey.OrSignUpWith),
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

                                      BlocProvider.of<SignUpPersonalBlocs>(
                                              context)
                                          .add(signUpWithFacebook(context));
                                    },
                                    splashColor: AppColors.transparent,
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

                                      BlocProvider.of<SignUpPersonalBlocs>(
                                              context)
                                          .add(signUpWithGmail(context));
                                    },
                                    splashColor: AppColors.transparent,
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
                );
              },
            ),
            BlocBuilder<SignUpPersonalBlocs, SignUpPersonalStates>(
              builder: (context, state) {
                return Visibility(
                  visible: state.loadingSocial,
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
      ),
    );
  }

  String? _validate(SignUpPersonalStates state, String field) {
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
