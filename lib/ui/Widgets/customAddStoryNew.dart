import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';

import '../../local_storage/shared_prefernce_services.dart';

class CustomAddStoryNew extends StatefulWidget {
  const CustomAddStoryNew({Key? key, this.onTapIcon,}) : super(key: key);

  final VoidCallback? onTapIcon;

  @override
  State<CustomAddStoryNew> createState() => CustomAddStoryNewState();
}

class CustomAddStoryNewState extends State<CustomAddStoryNew> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 70,
              height: 70,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.transparent,
                  width: 1,
                ),
                color: AppColors.whiteColor,
              ),
              child:  ClipRRect(
                borderRadius: BorderRadius.circular(55.0),
                child: SizedBox(
                  height: 55,
                  width: 55,
                  child: CachedNetworkImage(
                    imageUrl: LocalStorageService().loadUserModel()?.avatar! ?? "",
                    fit: BoxFit.fill,
                  )
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: widget.onTapIcon ?? () {},
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.newFont,
                  ),
                  child: Icon(
                    Icons.add,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
