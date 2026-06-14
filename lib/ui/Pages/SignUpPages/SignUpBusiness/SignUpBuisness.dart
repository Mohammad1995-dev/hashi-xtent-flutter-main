import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/SignUp/model/SignUp_model.dart';
import 'package:hashi/main_sdk/apis/user/userTypes.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_blocs.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_states.dart';
import 'package:hashi/ui/Widgets/customTextFieldSearch.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class SignUpBuisness extends StatefulWidget {
  const SignUpBuisness({super.key});

  @override
  State<SignUpBuisness> createState() => _SignUpBuisnessState();
}

class _SignUpBuisnessState extends State<SignUpBuisness> {
  TextEditingController? controllerName = new TextEditingController(text: "");
  TextEditingController? controllerEmail = new TextEditingController(text: "");
  TextEditingController? controllerPass = new TextEditingController(text: "");
  TextEditingController? controllerRePass = new TextEditingController(text: "");
  TextEditingController? controllerMob = new TextEditingController(text: "");
  TextEditingController CategoryController =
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
        create: (context) => SignUpBuisnessBlocs()
          ..add(Animate2(0, 0, 30, 16, FontWeight.w400))
          ..add(GetAllBusinessCategory()),
        child: BlocBuilder<SignUpBuisnessBlocs, SignUpBuisnessStates>(
          builder: (context, state) {
            return Column(
              children: [
                Expanded(
                  child: ListView(
                    physics: BouncingScrollPhysics(),
                    padding: EdgeInsets.symmetric(horizontal: 24),
                    children: [
                      AnimatedDefaultTextStyle(
                        duration: Duration(milliseconds: 300),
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
                        duration: Duration(milliseconds: 300),
                        height: state.animateHeight,
                      ),
                      Row(
                        children: [
                          AnimatedContainer(
                            duration: Duration(milliseconds: 300),
                            width: state.animateWidth,
                          ),
                          AnimatedDefaultTextStyle(
                            duration: Duration(milliseconds: 300),
                            style: TextStyle(
                              fontSize: state.animateFontSize1,
                              color: AppColors.blackColor,
                              fontWeight: FontWeight.w700,
                            ),
                            child: Text(
                              getTrans(LangKey.Business),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 32,
                      ),
                      CustomTextFormField(
                        controller: controllerName,
                        labelText: getTrans(LangKey.BusinessName),
                        validatorFun: (p0) {
                          return _validate(state, "name");
                        },
                      ),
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
                        height: 14,
                      ),
                      CustomTextFieldSearch(
                        controller: CategoryController,
                        data: state.categories,
                        loading: state.loadingCategories,
                        labelText: getLang(context, LangKey.Category),
                        errorText: _validate(state, "category_id"),
                        onGetSelectedValueFun: (val) {
                          CategoryModel categoryModel = state.categories
                              .where((element) => element.title == val)
                              .first;
                          BlocProvider.of<SignUpBuisnessBlocs>(context)
                              .add(SelectBuisness(categoryModel));
                          return val;
                        },
                        selectedValue: state.selectedBusiness == null
                            ? null
                            : state.selectedBusiness!.title,
                      ),
                      SizedBox(
                        height: 40,
                      ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            height: 24,
                            width: 24,
                            child: Checkbox(
                                value: state.isOk,
                                fillColor: MaterialStatePropertyAll(
                                    AppColors.secondColor),
                                onChanged: (value) {
                                  BlocProvider.of<SignUpBuisnessBlocs>(context)
                                      .add(ToggelCheck(value!));
                                }),
                          ),
                          SizedBox(
                            width: 14,
                          ),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(
                                    text: getTrans(LangKey.BySigningUpAgree),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () => Navigator.pushNamed(
                                          context, Routes.termsAndConditions),
                                    text: getTrans(LangKey.TermsConditions),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  TextSpan(
                                    text: ' ' + getTrans(LangKey.And) + ' ',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                  TextSpan(
                                    text: getTrans(LangKey.PrivacyPolicy),
                                    recognizer: TapGestureRecognizer()
                                      ..onTap = () => Navigator.pushNamed(
                                          context, Routes.privacyPolicy),
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 14,
                      ),
                      Row(
                        children: [
                          Expanded(
                            child: CustomeElevatedButton(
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
                                if (!state.isOk) {
                                  Fluttertoast.showToast(
                                      msg: getTrans(
                                          LangKey.AgreeTermsConditions));
                                  return;
                                }
                                FocusScope.of(context).unfocus();

                                SignUpBodyModel signUpBodyModel =
                                    SignUpBodyModel();
                                signUpBodyModel.type = UserType.Business;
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
                                signUpBodyModel.category_id =
                                    state.selectedBusiness == null
                                        ? 0
                                        : state.selectedBusiness!.id;
                                BlocProvider.of<SignUpBuisnessBlocs>(context)
                                    .add(SignUp(signUpBodyModel, context));
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  String? _validate(SignUpBuisnessStates state, String field) {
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
