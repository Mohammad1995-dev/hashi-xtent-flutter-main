import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';

class CustomAddStory extends StatefulWidget {
  /*
  final int imageCount;
  const CustomAddStory({
    required this.imageCount,
  });
*/

  const CustomAddStory({Key? key, this.isNew = false,}) : super(key: key);

  final bool isNew;


  @override
  State<CustomAddStory> createState() => CustomAddStoryState();
}

class CustomAddStoryState extends State<CustomAddStory> {
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              width: 65,
              height: 65,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.newFont,
                  width: 2,
                ),
                color: AppColors.whiteColor,
              ),
              child: CircleAvatar(
                backgroundColor: AppColors.homeBackGround,
                child: SizedBox(
                  height: 55,
                  width: 55,
                ),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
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
          ],
        )
        // Text(
        //   getLang(context, LangKey.AddStory),
        //   style: TextStyle(
        //       fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.font),
        // )
      ],
    );
  }
}


/**
 * Container(
      height: 70,
      width: 80,
      child: Column(
        children: [
          Container(
            height: 60,
            width: 60,
            child: Stack(
              children: [
                Container(child: Image.asset(Assets.Story)),
                Stack(
                  children: [
                    Positioned.fill(
                      child: Container(
                        margin: EdgeInsets.all(3),
                        decoration: BoxDecoration(
                            color: AppColors.Grey.withOpacity(0.5),
                            borderRadius: BorderRadius.circular(50)),
                      ),
                    ),
                    Positioned(
                        right: 17.5,
                        top: 17.5,
                        child: SvgIcon(
                          SvgIcons.addRoundedFilled,
                          size: 25,
                        )),
                  ],
                )
              ],
            ),
          ),
          Text(
            'Add story',
            style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.font),
          )
        ],
      ),
    );
 */