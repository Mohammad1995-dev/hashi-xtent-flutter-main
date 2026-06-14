import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';

class CustomDropdownButton1 extends StatefulWidget {
  final List<dynamic> data;
  final String? hintText;
  final String? Function(dynamic)? onChangeFun;
  final dynamic selectedValue;
  final bool loading;
  final String? errorText;
  const CustomDropdownButton1({
    required this.data,
    required this.hintText,
    required this.onChangeFun,
    required this.selectedValue,
    this.loading = false,
    this.errorText,
  });

  @override
  State<CustomDropdownButton1> createState() => CustomDropdownButton1State();
}

class CustomDropdownButton1State extends State<CustomDropdownButton1> {
  @override
  Widget build(BuildContext context) {
    bool isArabic = LocalStorageService().language == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton2<dynamic>(
                  alignment:
                      isArabic ? Alignment.centerRight : Alignment.centerLeft,
                  buttonStyleData: ButtonStyleData(
                    height: 50,
                    width: 100,
                    padding: const EdgeInsets.only(left: 14, right: 14),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: widget.errorText != null
                            ? AppColors.redColor
                            : AppColors.lightGrey,
                        width: widget.errorText != null ? 1 : 0,
                      ),
                      borderRadius: BorderRadius.circular(3),
                      color: AppColors.whiteColor,
                    ),
                  ),
                  iconStyleData: IconStyleData(
                    icon: widget.loading
                        ? Padding(
                            padding: const EdgeInsets.all(8.0),
                            child: SizedBox(
                              height: 15,
                              width: 15,
                              child: CircularProgressIndicator(
                                color: AppColors.blackColor,
                                strokeWidth: 2,
                              ),
                            ),
                          )
                        : Icon(
                            Icons.keyboard_arrow_down,
                          ),
                    iconSize: 30,
                    iconEnabledColor: AppColors.blackColor,
                    openMenuIcon: Icon(
                      Icons.keyboard_arrow_up,
                      size: 30,
                      color: AppColors.font,
                    ),
                  ),
                  hint: Text(
                    widget.hintText ?? '',
                    style: TextStyle(
                      fontSize: 14,
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.w400,
                    ),
                  ),
                  value: widget.selectedValue,
                  items: widget.data.map(
                    (value) {
                      return DropdownMenuItem<dynamic>(
                        value: value,
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width - 116,
                          child: Text(
                            value.runtimeType == CategoryModel
                                ? value.phone ?? ''
                                : isArabic
                                    ? value.name_ar
                                    : value.name_en,
                            style: TextStyle(
                              fontSize: 14,
                              color: widget.selectedValue == value
                                  ? AppColors.font
                                  : AppColors.lightGrey,
                            ),
                          ),
                        ),
                      );
                    },
                  ).toList(),
                  onChanged: widget.onChangeFun,
                  dropdownStyleData: DropdownStyleData(
                    maxHeight: 200,
                    //width: 200,
                    padding: EdgeInsets.all(1),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(3),
                      color: AppColors.whiteColor,
                    ),
                    offset: const Offset(0, 0),
                    scrollbarTheme: ScrollbarThemeData(
                      radius: const Radius.circular(3),
                      thumbColor: MaterialStateProperty.all(
                        AppColors.font.withOpacity(0.2),
                      ),
                      thickness: MaterialStateProperty.all<double>(6),
                      thumbVisibility: MaterialStateProperty.all<bool>(true),
                    ),
                  ),
                  menuItemStyleData: MenuItemStyleData(
                    height: 40,
                    padding: EdgeInsets.only(left: 14, right: 14),
                    selectedMenuItemBuilder: (context, child) {
                      return Container(
                        color: AppColors.font.withOpacity(0.2),
                        padding: EdgeInsets.only(left: 14, right: 14),
                        child: DropdownMenuItem<dynamic>(
                          value: widget.selectedValue,
                          child: SizedBox(
                            width: MediaQuery.of(context).size.width - 110,
                            child: Text(
                              widget.selectedValue.runtimeType == CategoryModel
                                  ? widget.selectedValue.phone ?? ''
                                  : isArabic
                                      ? widget.selectedValue.name_ar
                                      : widget.selectedValue.name_en,
                              style: TextStyle(
                                fontSize: 14,
                                color: AppColors.font,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ],
        ),
        if (widget.errorText != null)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Text(
              widget.errorText ?? '',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.redColor,
                fontWeight: FontWeight.w400,
              ),
            ),
          )
      ],
    );
  }
}
