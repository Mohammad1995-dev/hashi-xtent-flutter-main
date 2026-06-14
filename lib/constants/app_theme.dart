import 'package:flutter/material.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';

ThemeData themeData() {
  return ThemeData(
    fontFamily: LocalStorageService().language == null ||
            LocalStorageService().language == 'en'
        ? AppFonts.OpenSans
        : AppFonts.Tajawal, // GoogleFonts.readexPro().fontFamily,
    brightness: Brightness.light,
    appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0.0,
        backgroundColor: AppColors.transparent,
        titleTextStyle: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w500,
            // GoogleFonts.readexPro().fontFamily,
            color: AppColors.blackColor)),
    primaryColor: AppColors.blackColor,
    textSelectionTheme: const TextSelectionThemeData(
        cursorColor: AppColors.blackColor,
        selectionColor: AppColors.lightGrey,
        selectionHandleColor: AppColors.blackColor),
    //iconTheme: const IconThemeData(color: AppColors.blackColor),
    inputDecorationTheme: const InputDecorationTheme(
      hintStyle: TextStyle(color: AppColors.lightGrey),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(
          color: AppColors.lightGrey,
        ),
      ),
      contentPadding: EdgeInsets.only(left: 10.0, right: 10.0),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(10)),
        borderSide: BorderSide(
          color: AppColors.lightGrey,
        ),
      ),
      focusColor: AppColors.blackColor,
      //iconColor: AppColors.blackColor,
      floatingLabelStyle: TextStyle(color: AppColors.blackColor),
      labelStyle: TextStyle(
        color: AppColors.blackColor,
        fontWeight: FontWeight.w500,
      ),
      counterStyle: TextStyle(color: AppColors.blackColor),
    ),
    elevatedButtonTheme: ElevatedButtonThemeData(
      style: ButtonStyle(
        padding: MaterialStateProperty.all(
            const EdgeInsets.symmetric(horizontal: 20.0, vertical: 15)),
        overlayColor:
            MaterialStateProperty.all(AppColors.whiteColor.withAlpha(50)),
        foregroundColor: MaterialStateProperty.all(AppColors.whiteColor),
        backgroundColor: MaterialStateProperty.all(AppColors.blackColor),
        elevation: MaterialStateProperty.all(0),
        shape: MaterialStateProperty.all(
          RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(15.0),
          ),
        ),
        textStyle: MaterialStateProperty.all(
          const TextStyle(
              color: AppColors.whiteColor,
              fontSize: 18, // GoogleFonts.readexPro().fontFamily,
              fontWeight: FontWeight.w300),
        ),
      ),
    ),
  );
}

/**
 * 
    - family: Bold
      fonts:
        - asset: assets/fonts/OpenSans-Bold.ttf
        
    - family: BoldItalic
      fonts:
        - asset: assets/fonts/OpenSans-BoldItalic.ttf

    - family: ExtraBold
      fonts:
        - asset: assets/fonts/OpenSans-ExtraBold.ttf

    - family: ExtraBoldItalic
      fonts:
        - asset: assets/fonts/OpenSans-ExtraBoldItalic.ttf

    - family: Italic
      fonts:
        - asset: assets/fonts/OpenSans-Italic.ttf

    - family: Light
      fonts:
        - asset: assets/fonts/OpenSans-Light.ttf

    - family: LightItalic
      fonts:
        - asset: assets/fonts/OpenSans-LightItalic.ttf

    - family: Regular
      fonts:
        - asset: assets/fonts/OpenSans-Regular.ttf

    - family: Semibold
      fonts:
        - asset: assets/fonts/OpenSans-Semibold.ttf

    - family: SemiboldItalic
      fonts:
        - asset: assets/fonts/OpenSans-SemiboldItalic.ttf
 */
class AppFonts {
  AppFonts._();
  static const OpenSans = "OpenSans";
  static const Tajawal = "Tajawal";
  //static const light =      "Light";    //300
  //static const regular =    "Regular";  //400
  //static const semibold =   "Semibold"; //600
  //static const bold =       "Bold";     //700
  //static const extraBold =  "ExtraBold";//800
  //static const lightItalic = "LightItalic";
  //static const italic = "Italic";
  //static const boldItalic = "BoldItalic";
  //static const extraBoldItalic = "ExtraBoldItalic";
  //static const semiboldItalic = "SemiboldItalic";
}

class AppColors {
  AppColors._();
  static const blackColor = Color(0xFF000000);
  static const whiteColor = Colors.white;
  static const redColor = Color(0xffE53C57);
  static const lightGrey = Color(0xFFc7c7c7);
  static const lightGrey1 = Color(0xFFefefef);
  static const Grey = Colors.grey;
  static const darkGrey = Color(0xFF898A8D);
  static const homeBackGround = Color(0xFFF9F9F9);
  static const green = Color(0xFF01BF65);

  static const transparent = Colors.transparent;
  static const blueColor = Colors.blue;
  static const orange = Color(0xFFE95740);
  static const redColorUser = Color(0xFFE71824);

  static const gradientSplash1 = Color(0xFF16002F);
  static const gradientSplash2 = Color(0xFFFF66F1);
  static const font = Color(0xFFA50414);
  static const newFont = Color(0xFFA50414);
  static const fontDark = Color(0xFF373a70);
  static const gradientButton1 = Color(0xFFA50414);
  static const gradientButton2 = Color(0xFFA50414);
  static const secondColor = Color(0xFFE1851E);

  static const lightColor = Colors.white;
  static const darkColor = Color(0xFF000000);
  static const appBarColorDark = Color(0xFF313741);

}
