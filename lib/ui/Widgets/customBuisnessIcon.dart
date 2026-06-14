import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/assets.dart';

class CustomBuisnessIcon extends StatefulWidget {
  final String imageUrl;
  const CustomBuisnessIcon({
    required this.imageUrl,
  });

  @override
  State<CustomBuisnessIcon> createState() => CustomBuisnessIconState();
}

class CustomBuisnessIconState extends State<CustomBuisnessIcon> {
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(55.0),
      child: Container(
        width: 60,
        height: 60,
        color: AppColors.whiteColor,
        child: CachedNetworkImage(
          imageUrl: widget.imageUrl,
          fit: BoxFit.cover,
        ),
      ),
    );    // return DottedBorder(
    //   borderType: BorderType.RRect,
    //   color: AppColors.font,
    //   padding: EdgeInsets.zero,
    //   radius: Radius.circular(30),
    //   strokeWidth: 2,
    //   child: Container(
    //     clipBehavior: Clip.hardEdge,
    //     width: 60,
    //     height: 60,
    //     decoration: BoxDecoration(
    //       borderRadius: BorderRadius.circular(30),
    //       color: AppColors.whiteColor,
    //     ),
    //     child: CircleAvatar(
    //       backgroundColor: AppColors.transparent,
    //       child: SizedBox(
    //         height: 59,
    //         width: 59,
    //         child: CircleAvatar(
    //             backgroundColor: AppColors.font.withOpacity(0.1),
    //             child: CachedNetworkImage(
    //               imageUrl: widget.imageUrl,
    //               height: 59,
    //               width: 59,
    //               fit: BoxFit.cover,
    //             )),
    //       ),
    //     ),
    //   ),
    // );
  }
}
