import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashtagable/widgets/hashtag_text_field.dart';

class CustomTextFormField extends StatefulWidget {
  final TextEditingController? controller;
  final String? labelText;
  final String? Function(String?)? validatorFun;
  final void Function()? onTapFun;
  final String? Function(String?)? onFieldSubmittedFun;
  final String? Function(String?)? onChangeFun;
  final void Function(RawKeyEvent)? handleOnKeyEvent;
  final TextInputType? textInputType;
  final bool? isPassword;
  final bool isReadOnly;
  final bool isEnabled;
  final int? maxLines;
  final TextInputAction textInputAction;
  final int type;
  final Widget suffixIcon;
  final String? Function(String?)? onDetectionTypedFun;
  final void Function()? onDetectionFinishedFun;
  final double labelFontSize;
  final Color labelColor;
  CustomTextFormField(
      {required this.controller,
      required this.labelText,
      required this.validatorFun,
      this.onTapFun,
      this.onFieldSubmittedFun,
      this.onChangeFun,
      this.handleOnKeyEvent,
      this.textInputType,
      this.isPassword = false,
      this.isReadOnly = false,
      this.isEnabled = true,
      this.maxLines = 1,
      this.textInputAction = TextInputAction.next,
      this.type = 1,
      this.suffixIcon = const SizedBox(),
      this.onDetectionTypedFun,
      this.onDetectionFinishedFun,
      this.labelFontSize = 14,
      this.labelColor = AppColors.blackColor});

  @override
  _CustomTextFormFieldState createState() => _CustomTextFormFieldState();
}

class _CustomTextFormFieldState extends State<CustomTextFormField> {
  @override
  Widget build(BuildContext context) {
    return widget.type == 1
        ? Container(
            //height: 40,
            decoration: BoxDecoration(),
            child: Theme(
              data: Theme.of(context).copyWith(
                colorScheme: ThemeData().colorScheme.copyWith(
                      primary: AppColors.font,
                    ),
              ),
              child: RawKeyboardListener(
                focusNode: FocusNode(),
                onKey: widget.handleOnKeyEvent,
                child: TextFormField(
                  textInputAction: widget.textInputAction,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    color: AppColors.fontDark,
                  ),
                  controller: widget.controller,
                  obscureText: widget.isPassword!,
                  obscuringCharacter: "*",
                  keyboardType: widget.textInputType != null
                      ? widget.textInputType
                      : TextInputType.text,
                  decoration: InputDecoration(
                    suffixIcon: widget.suffixIcon,
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(
                        color: AppColors.lightGrey,
                        width: 0,
                      ),
                    ),
                    disabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(
                        color: AppColors.lightGrey,
                        width: 0,
                      ),
                    ),
                    errorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(
                        color: AppColors.redColor,
                        width: 1,
                      ),
                    ),
                    focusedErrorBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(
                        color: AppColors.redColor,
                        width: 1,
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(3),
                      borderSide: BorderSide(
                        color: AppColors.font,
                        width: 1,
                      ),
                    ),
                    focusColor: AppColors.redColor,
                    hintStyle: TextStyle(
                      color: AppColors.lightGrey,
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    alignLabelWithHint: true,
                    labelText: widget.labelText,
                    contentPadding:
                        (widget.maxLines != null && widget.maxLines! > 1)
                            ? EdgeInsets.only(top: 15, right: 15, left: 15)
                            : EdgeInsets.all(10),
                    labelStyle: TextStyle(
                      fontSize: widget.labelFontSize,
                      color: widget.labelColor,
                      fontWeight: FontWeight.w400,
                      height: 2,
                    ),
                    floatingLabelStyle: TextStyle(
                      fontSize: 14,
                      color: AppColors.font,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  autovalidateMode: AutovalidateMode.always,
                  validator: widget.validatorFun,
                  readOnly: widget.isReadOnly,
                  enabled: widget.isEnabled,
                  onTap: widget.onTapFun,
                  maxLines: widget.maxLines,
                  onFieldSubmitted: widget.onFieldSubmittedFun,
                ),
              ),
            ),
          )
        : widget.type == 2
            ? Container(
                width: 70,
                child: TextFormField(
                  controller: widget.controller,
                  onChanged: (value) {
                    if (value.length > 0) {
                      FocusScope.of(context).nextFocus();
                    } else {
                      FocusScope.of(context).previousFocus();
                    }
                  },
                  maxLength: 1,
                  textAlign: TextAlign.center,
                  textDirection: TextDirection.ltr,
                  maxLines: 1,
                  style: TextStyle(
                      fontSize: 40,
                      color: AppColors.font,
                      fontWeight: FontWeight.w400),
                  showCursor: false,
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                      hintText: "-",
                      hintStyle: TextStyle(
                          fontSize: 40,
                          color: AppColors.blackColor,
                          fontWeight: FontWeight.w400),
                      counterText: "",
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide:
                            BorderSide(color: AppColors.lightGrey, width: 1),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: BorderSide(color: AppColors.font, width: 1),
                      ),
                      filled: true,
                      fillColor: AppColors.whiteColor,
                      contentPadding: EdgeInsets.symmetric(vertical: 5)),
                ),
              )
            : Container(
                //height: 40,
                decoration: BoxDecoration(),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: ThemeData().colorScheme.copyWith(
                          primary: AppColors.font,
                        ),
                  ),
                  child: HashTagTextField(
                    controller: widget.controller,
                    smartQuotesType: SmartQuotesType.enabled,
                    basicStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.fontDark,
                    ),
                    decoratedStyle: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      color: AppColors.blueColor,
                    ),
                    keyboardType: TextInputType.multiline,
                    decoration: InputDecoration(
                      suffixIcon: widget.suffixIcon,
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: BorderSide(
                          color: AppColors.lightGrey,
                          width: 0,
                        ),
                      ),
                      disabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: BorderSide(
                          color: AppColors.lightGrey,
                          width: 0,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: BorderSide(
                          color: AppColors.redColor,
                          width: 1,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: BorderSide(
                          color: AppColors.redColor,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(3),
                        borderSide: BorderSide(
                          color: AppColors.font,
                          width: 1,
                        ),
                      ),
                      focusColor: AppColors.redColor,
                      hintStyle: TextStyle(
                        color: AppColors.lightGrey,
                      ),
                      filled: true,
                      fillColor: Colors.white,
                      alignLabelWithHint: true,
                      labelText: widget.labelText,
                      contentPadding:
                          (widget.maxLines != null && widget.maxLines! > 1)
                              ? EdgeInsets.only(top: 15, left: 15)
                              : EdgeInsets.all(10),
                      labelStyle: TextStyle(
                        fontSize: 14,
                        color: AppColors.blackColor,
                        fontWeight: FontWeight.w400,
                        height: 2,
                      ),
                      floatingLabelStyle: TextStyle(
                        fontSize: 14,
                        color: AppColors.font,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                    onDetectionTyped: widget.onDetectionTypedFun,
                    onDetectionFinished: widget.onDetectionFinishedFun,
                    readOnly: widget.isReadOnly,
                    enabled: widget.isEnabled,
                    onTap: widget.onTapFun,
                    maxLines: widget.maxLines,
                    decorateAtSign: true,
                    onChanged: widget.onChangeFun,
                  ),
                ),
              );
  }
}



/**
 * 
 * HashTagText(
                          text:
                              "#Welcome to #hashtagable\n This is #ReadOnlyText",
                          basicStyle:
                              TextStyle(fontSize: 22, color: Colors.black),
                          decoratedStyle:
                              TextStyle(fontSize: 22, color: Colors.blue),
                          textAlign: TextAlign.center,
                          onTap: (text) {
                            print(text);
                          },
                        );
 *  */                    