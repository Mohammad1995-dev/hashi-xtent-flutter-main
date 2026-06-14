import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';

class CustomeElevatedButton extends StatefulWidget {
  final String? text;
  final void Function()? onPressedFun;
  final bool enable;
  final int type;
  final double fontSize;
  final Color? color;
  final Color? fontColor;
  final double hPadding;
  final double vPadding;
  final Widget? child;
  const CustomeElevatedButton({
    required this.text,
    required this.onPressedFun,
    this.enable = true,
    this.type = 1,
    this.fontSize = 16,
    this.color,
    this.fontColor = AppColors.whiteColor,
    this.hPadding = 20,
    this.vPadding = 15,
    this.child = null,
  });

  @override
  _CustomeElevatedButtonState createState() => _CustomeElevatedButtonState();
}

class _CustomeElevatedButtonState extends State<CustomeElevatedButton> {
  @override
  Widget build(BuildContext context) {
    return widget.type == 1
        ? Container(
            decoration: BoxDecoration(
              boxShadow: [
                BoxShadow(
                  color: AppColors.blackColor.withOpacity(0.25),
                  blurRadius: 4,
                  spreadRadius: 2,
                  offset: Offset(0, 2),
                )
              ],
              gradient: LinearGradient(
                colors: [
                  widget.enable
                      ? (widget.color == null
                          ? AppColors.gradientButton1
                          : widget.color!)
                      : AppColors.lightGrey,
                  widget.enable
                      ? (widget.color == null
                          ? AppColors.gradientButton2
                          : widget.color!)
                      : AppColors.lightGrey,
                ],
                begin: Alignment.centerRight,
                end: Alignment.centerLeft,
                tileMode: TileMode.clamp,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              clipBehavior: Clip.hardEdge,
              onPressed: widget.onPressedFun,
              child: Text(
                widget.text ?? '',
                style: TextStyle(
                  fontSize: widget.fontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: ButtonStyle(
                padding: MaterialStateProperty.all(
                  EdgeInsets.symmetric(
                    horizontal: widget.hPadding,
                    vertical: widget.vPadding,
                  ),
                ),
                shape: MaterialStateProperty.all(
                  RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                backgroundColor: MaterialStateProperty.all(widget.enable
                    ? AppColors.transparent
                    : AppColors.lightGrey),
              ),
            ),
          )
        : widget.type == 2
            ? DottedBorder(
                borderType: BorderType.RRect,
                color: AppColors.secondColor,
                padding: EdgeInsets.zero,
                radius: Radius.circular(3),
                strokeWidth: 2,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3),
                    gradient: LinearGradient(
                      colors: [
                        widget.enable
                            ? (widget.color == null
                                ? AppColors.gradientButton1
                                : widget.color!)
                            : AppColors.lightGrey,
                        widget.enable
                            ? (widget.color == null
                                ? AppColors.gradientButton2
                                : widget.color!)
                            : AppColors.lightGrey,
                      ],
                      begin: Alignment.centerRight,
                      end: Alignment.centerLeft,
                      tileMode: TileMode.clamp,
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          clipBehavior: Clip.hardEdge,
                          onPressed: widget.onPressedFun,
                          child: Text(
                            widget.text ?? '',
                            style: TextStyle(
                              fontSize: widget.fontSize,
                              fontWeight: FontWeight.w600,
                              color: widget.fontColor,
                            ),
                          ),
                          style: ButtonStyle(
                            shape: MaterialStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            backgroundColor: MaterialStateProperty.all(
                              widget.enable
                                  ? AppColors.transparent
                                  : AppColors.whiteColor,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
            : widget.type == 3
                ? Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        width: 1,
                        color: AppColors.gradientButton1,
                      ),
                      gradient: LinearGradient(
                        colors: [
                          widget.enable
                              ? (widget.color == null
                                  ? AppColors.gradientButton1
                                  : widget.color!)
                              : AppColors.lightGrey,
                          widget.enable
                              ? (widget.color == null
                                  ? AppColors.gradientButton2
                                  : widget.color!)
                              : AppColors.lightGrey,
                        ],
                        begin: Alignment.centerRight,
                        end: Alignment.centerLeft,
                        tileMode: TileMode.clamp,
                      ),
                    ),
                    child: ElevatedButton(
                      clipBehavior: Clip.hardEdge,
                      onPressed: widget.onPressedFun,
                      child: widget.child ??
                          Text(
                            widget.text ?? '',
                            style: TextStyle(
                              fontSize: widget.fontSize,
                              fontWeight: FontWeight.w600,
                              color: widget.fontColor,
                            ),
                          ),
                      style: ButtonStyle(
                        padding: MaterialStateProperty.all(
                          EdgeInsets.symmetric(
                            horizontal: widget.hPadding - 1,
                            vertical: widget.vPadding - 1,
                          ),
                        ),
                        shape: MaterialStateProperty.all(
                          RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(3),
                          ),
                        ),
                        backgroundColor: MaterialStateProperty.all(widget.enable
                            ? AppColors.transparent
                            : AppColors.lightGrey),
                      ),
                    ),
                  )
                : widget.type == 4
                    ? Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          gradient: LinearGradient(
                            colors: [
                              widget.enable
                                  ? (widget.color == null
                                      ? AppColors.gradientButton1
                                      : widget.color!)
                                  : AppColors.lightGrey,
                              widget.enable
                                  ? (widget.color == null
                                      ? AppColors.gradientButton2
                                      : widget.color!)
                                  : AppColors.lightGrey,
                            ],
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                            tileMode: TileMode.clamp,
                          ),
                        ),
                        child: ElevatedButton(
                          clipBehavior: Clip.hardEdge,
                          onPressed: widget.onPressedFun,
                          child: widget.child ??
                              Text(
                                widget.text ?? '',
                                style: TextStyle(
                                  fontSize: widget.fontSize,
                                  fontWeight: FontWeight.w600,
                                  color: widget.fontColor,
                                ),
                              ),
                          style: ButtonStyle(
                            padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(
                                horizontal: widget.hPadding,
                                vertical: widget.vPadding,
                              ),
                            ),
                            shape: MaterialStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            backgroundColor: MaterialStateProperty.all(
                                widget.enable
                                    ? AppColors.transparent
                                    : AppColors.lightGrey),
                          ),
                        ),
                      )
                    : Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(3),
                          gradient: LinearGradient(
                            colors: [
                              widget.enable
                                  ? (widget.color == null
                                      ? AppColors.gradientButton1
                                      : widget.color!)
                                  : AppColors.lightGrey,
                              widget.enable
                                  ? (widget.color == null
                                      ? AppColors.gradientButton2
                                      : widget.color!)
                                  : AppColors.lightGrey,
                            ],
                            begin: Alignment.centerRight,
                            end: Alignment.centerLeft,
                            tileMode: TileMode.clamp,
                          ),
                        ),
                        child: ElevatedButton(
                          clipBehavior: Clip.hardEdge,
                          onPressed: widget.onPressedFun,
                          child: Text(
                            widget.text ?? '',
                            style: TextStyle(
                              fontSize: widget.fontSize,
                              fontWeight: FontWeight.w600,
                              color: widget.fontColor,
                            ),
                          ),
                          style: ButtonStyle(
                            padding: MaterialStateProperty.all(
                              EdgeInsets.symmetric(
                                horizontal: widget.hPadding,
                                vertical: widget.vPadding,
                              ),
                            ),
                            shape: MaterialStateProperty.all(
                              RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(3),
                              ),
                            ),
                            backgroundColor: MaterialStateProperty.all(
                              widget.enable
                                  ? AppColors.transparent
                                  : AppColors.lightGrey,
                            ),
                          ),
                        ),
                      );
  }
}
