import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:textfield_search/textfield_search.dart';

class CustomTextFieldSearch extends StatefulWidget {
  final TextEditingController controller;
  final List<dynamic> data;
  final String? labelText;
  final String? Function(dynamic)? onGetSelectedValueFun;
  final String? selectedValue;
  final bool loading;
  final String? errorText;
  final double? radius;
  final bool isCountry;

  const CustomTextFieldSearch({
    required this.controller,
    required this.data,
    required this.labelText,
    required this.onGetSelectedValueFun,
    required this.selectedValue,
    this.loading = false,
    this.isCountry = false,
    this.errorText,
    this.radius
  });

  @override
  State<CustomTextFieldSearch> createState() => CustomTextFieldSearchState();
}

class CustomTextFieldSearchState extends State<CustomTextFieldSearch> {
  @override
  Widget build(BuildContext context) {
    bool isArabic = LocalStorageService().language == 'ar';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // salek fix phone error
            Expanded(
              child: TextFieldSearch(
                initialList: widget.data
                    .map((e) => widget.isCountry
                    ? (isArabic ? e.name_ar : e.name_en) ?? ''
                    : (isArabic ? e.sub_title : e.title) ?? '')
                    .toList(),
                label: widget.labelText ?? '',
                controller: widget.controller,
                getSelectedValue: widget.onGetSelectedValueFun,
                textStyle: TextStyle(color: AppColors.blackColor, fontSize: 14),
                decoration: InputDecoration(
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(widget.radius ?? 3),
                    borderSide: BorderSide(
                      color: widget.errorText != null
                          ? AppColors.redColor
                          : AppColors.lightGrey,
                      width: widget.errorText != null ? 1 : 0,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(widget.radius ?? 3),
                    borderSide: BorderSide(
                      color: widget.errorText != null
                          ? AppColors.redColor
                          : AppColors.lightGrey,
                      width: widget.errorText != null ? 1 : 0,
                    ),
                  ),
                  focusColor: Colors.grey,
                  hintStyle: TextStyle(color: AppColors.lightGrey),
                  label: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Text(widget.labelText ?? ''),
                  ),
                  floatingLabelStyle:
                      TextStyle(color: AppColors.font, fontSize: 14),
                  filled: true,
                  fillColor: Colors.white,
                  contentPadding: EdgeInsets.symmetric(horizontal: 4),
                  prefixStyle: TextStyle(color: AppColors.lightGrey),
                  prefix: SizedBox(
                    width: 8,
                  ),
                  suffixIcon: widget.loading
                      ? Padding(
                          padding: const EdgeInsets.all(17),
                          child: SizedBox(
                            height: 14,
                            width: 14,
                            child: CircularProgressIndicator(
                              color: AppColors.blackColor,
                              strokeWidth: 1.5,
                            ),
                          ),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(8),
                          child: Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.blackColor,
                            size: 30,
                          ),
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
