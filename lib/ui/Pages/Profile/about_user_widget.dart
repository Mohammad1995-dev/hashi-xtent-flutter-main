import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'map_location_widget.dart';

class AboutUserItem extends StatelessWidget {
  final String title;
  final String value;
  final bool isLocation;

  final String? userName;
  final String? fullAddress;
  final String? lat;
  final String? lng;

  AboutUserItem({required this.title, required this.value, this.isLocation = false,
    this.fullAddress, this.userName, this.lat, this.lng});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding:
          EdgeInsetsDirectional.only(top: 5, bottom: 10, end: 10, start: 20),
      color: AppColors.whiteColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "${title}",
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.normal,
              color: AppColors.darkGrey,
            ),
          ),
          InkWell(
            onTap:() {
              if(isLocation)
              _handleTap(context);
            },
            child: Text(
              "${value}",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isLocation ? AppColors.blueColor : AppColors.blackColor,
              ),
            ),
          ),
          Divider(
            thickness: 1,
          ),
        ],
      ),
    );
  }
  void _handleTap(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.6),
      elevation: 0,
      isScrollControlled: true,
      constraints: BoxConstraints(
          minHeight: MediaQuery.sizeOf(context).height * 0.3, maxHeight: MediaQuery.sizeOf(context).height * 0.45),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5, tileMode: TileMode.mirror),
          child: MapLocationWidget(fullAddress: fullAddress ?? "" , title: userName ?? "", lat: lat ?? "", lng: lng ?? ""),
        );
      },
    ).whenComplete(() {});

    print("تم النقر على الرابط: $value");
  }
}
