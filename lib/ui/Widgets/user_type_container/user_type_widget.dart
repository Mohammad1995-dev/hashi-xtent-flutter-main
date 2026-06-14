import 'package:flutter/material.dart';

import '../../../constants/app_theme.dart';
import '../../../constants/applocal.dart';
import '../../../constants/langKeys.dart';

class UserTypeContainer extends StatelessWidget {
  const UserTypeContainer({super.key, required this.isBusiness});

  final bool isBusiness;

  @override
  Widget build(BuildContext context) {

    String getTrans(key) {
      return getLang(context, key);
    }

    return isBusiness ? UnconstrainedBox(
      child: Container(
        // margin: EdgeInsets.only(left: 5, right: 5),
        padding: EdgeInsets.only(top: 2, bottom: 2, left: 7, right: 7),
        decoration: BoxDecoration(
          color: AppColors.redColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: AppColors.whiteColor, width: 1),
          gradient: LinearGradient(
            colors: [
              Color(0xFF0C3ECC), // #0C3ECC
              Color(0xFF0798DB), // #0798DB
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Text( getTrans(LangKey.business),
              style: TextStyle(
                color: AppColors.lightColor,
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    ) : UnconstrainedBox(
      child: Container(
        // margin: EdgeInsets.only(left: 5, right: 5),
        padding: EdgeInsets.only(top: 1, bottom: 1, left: 5, right: 5),
        decoration: BoxDecoration(
          color: AppColors.redColor,
          borderRadius:
          BorderRadius.circular(6),
          gradient: LinearGradient(
            colors: [
              Color(0xFF62615B), // #0C3ECC
              Color(0xFFACACAC), // #0798DB
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Row(
          children: [
            Text( getTrans(LangKey.individual),
              style: TextStyle(
                color: AppColors.lightColor,
                fontWeight: FontWeight.w400,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
