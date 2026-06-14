import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpMainPage/bloc/features_bloc.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class SignUpMain extends StatefulWidget {
  const SignUpMain({super.key});

  @override
  State<SignUpMain> createState() => _SignUpMainState();
}

class _SignUpMainState extends State<SignUpMain> {
  TextEditingController? controller = new TextEditingController(text: "");
  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: SvgIcon(
            isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
            size: 34,
          ),
        ),
      ),
      body: BlocProvider(
        create: (context) => FeaturesBloc()..add(GetFeaturesEvent()),
        child: BlocBuilder<FeaturesBloc, FeaturesState>(
          builder: (context, state) {
            return ListView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 24),
              children: [
                Text(
                  getTrans(LangKey.SignUp),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  getTrans(LangKey.SelectTypeUser),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(
                  height: 24,
                ),
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.signUpBuisness);
                  },
                  //splashColor: AppColors.font.withOpacity(0.7),
                  child: SignType(
                      Assets.signUpBusiness,
                      getTrans(LangKey.Business),
                      state.businessFeatures,
                      isArabic,
                      state),
                ),
                SizedBox(
                  height: 24,
                ),
                InkWell(
                  onTap: () {
                    Navigator.pushNamed(context, Routes.signUpPersonal);
                  },
                  child: SignType(
                      Assets.signUpPersonal,
                      getTrans(LangKey.Personal),
                      state.personalFeatures,
                      isArabic,
                      state),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget SignType(String image, String title, List<dynamic> features,
      bool isArabic, FeaturesState state) {
    return Container(
      height: 182,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(3),
        border: Border.all(
          color: AppColors.lightGrey,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            left: isArabic ? 0 : null,
            right: isArabic ? null : 0,
            bottom: 0,
            height: 150,
            child: isArabic
                ? Transform.flip(
                    flipX: isArabic,
                    child: Image.asset(
                      image,
                    ),
                  )
                : Image.asset(
                    image,
                  ),
          ),
          Positioned(
            right: isArabic ? 16 : null,
            left: isArabic ? null : 16,
            top: 24,
            height: 182,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AnimatedDefaultTextStyle(
                  duration: Duration(milliseconds: 400),
                  style: TextStyle(
                    fontSize: 18, // _size1,
                    color: AppColors.blackColor,
                    fontWeight: FontWeight.w700,
                  ),
                  child: Text(
                    title,
                    style: TextStyle(
                      //fontSize: 18,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                SizedBox(
                  height: 8,
                ),
                Visibility(
                  visible: state.loading,
                  child: Padding(
                    padding: const EdgeInsets.all(30),
                    child: SizedBox(
                      height: 25,
                      width: 25,
                      child: CircularProgressIndicator(
                        color: AppColors.font,
                        strokeWidth: 2,
                      ),
                    ),
                  ),
                ),
                Visibility(
                  visible: !state.loading,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: List.generate(
                      features.length,
                      (index) => Feature(features[index]),
                    ),
                  ),
                )
              ],
            ),
          )
        ],
      ),
    );
  }
}
