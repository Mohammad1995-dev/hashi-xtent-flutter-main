import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/local_storage/bloc/local_bloc.dart';
import 'package:hashi/main_sdk/apis/Packages/model/Package_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/Bank_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/Subscription_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/ui/Pages/AddressInformation/AddressInformation.dart';
import 'package:hashi/ui/Pages/AddressInformation/bloc/address_information_bloc.dart';
import 'package:hashi/ui/Pages/BankInfo/BankInfo.dart';
import 'package:hashi/ui/Pages/CreateStoryPage/CreateStoryPage.dart';
import 'package:hashi/ui/Pages/DeactivateAccount/DeactivateAccount.dart';
import 'package:hashi/ui/Pages/ForgetPasswordPage/ForgetPasswordPage.dart';
import 'package:hashi/ui/Pages/Home/Home.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_blocs.dart';
import 'package:hashi/ui/Pages/ImageShow/ImageShow.dart';
import 'package:hashi/ui/Pages/MainPage/MainPage.dart';
import 'package:hashi/ui/Pages/Notifications/Notifications.dart';
import 'package:hashi/ui/Pages/Payment/Payment.dart';
import 'package:hashi/ui/Pages/PostDetails/PostDetails.dart';
import 'package:hashi/ui/Pages/PostDetails/bloc/post_bloc.dart';
import 'package:hashi/ui/Pages/PrivacyPolicy/PrivacyPolicy.dart';
import 'package:hashi/ui/Pages/Profile/Profile.dart';
import 'package:hashi/ui/Pages/Profile/Test.dart';
import 'package:hashi/ui/Pages/ProfileInformation/ProfileInformation.dart';
import 'package:hashi/ui/Pages/ProfileInformation/bloc/profile_info_bloc.dart';
import 'package:hashi/ui/Pages/ReelDetails/ReelDetails.dart';
import 'package:hashi/ui/Pages/Search/Search.dart';
import 'package:hashi/ui/Pages/Search/bloc/search_bloc.dart';
import 'package:hashi/ui/Pages/Security/Security.dart';
import 'package:hashi/ui/Pages/Security/bloc/security_bloc.dart';
import 'package:hashi/ui/Pages/SetNewPasswordPage/SetNewPasswordPage.dart';
import 'package:hashi/ui/Pages/Setting/Setting.dart';
import 'package:hashi/ui/Pages/Setting/bloc/setting_bloc.dart';
import 'package:hashi/ui/Pages/SignInPage/SignInPage.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/SignUpBuisness.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/SignUpBusinessExtra.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_events.dart'
    as SignUpBuisness_events;
import 'package:hashi/ui/Pages/SignUpPages/SignUpMainPage/SignUpMainPage.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/SignUpPersonal.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/SignUpPersonalExtra.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_blocs.dart';
import 'package:hashi/ui/Pages/SplashScreenPage/splashScreenPage.dart';
import 'package:hashi/ui/Pages/StartPage/StartPage.dart';
import 'package:hashi/ui/Pages/StartPage/bloc/StartPage_events.dart';
import 'package:hashi/ui/Pages/StoryDetails/StoryDetails.dart';
import 'package:hashi/ui/Pages/SubscribePage/SubscribePage.dart';
import 'package:hashi/ui/Pages/Subscriptions/Subscriptions.dart';
import 'package:hashi/ui/Pages/TermsAndConditions/TermsAndConditions.dart';
import 'package:hashi/ui/Pages/otpVerificationPage/otpVerificationPage.dart';
import 'package:hashi/ui/Widgets/Report/bloc/report_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:page_transition/page_transition.dart';
import 'package:hashi/ui/Pages/BankInfo/bloc/BankInfo_blocs.dart';
import 'package:hashi/ui/Pages/SignInPage/bloc/SignIn_blocs.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_blocs.dart';
import 'package:hashi/ui/Pages/StartPage/bloc/StartPage_blocs.dart';
import 'package:nested/nested.dart';

class Routes {
  Routes._();

  static const String splashScreen = '/splashScreen';
  static const String home = '/home';
  static const String signUpMain = '/signUpMain';
  static const String otpVerification = '/otpVerification';
  static const String subscribePage = '/subscribePage';
  static const String signIn = '/signIn';
  static const String forgetPassword = '/forgetPassword';
  static const String setNewPassword = '/setNewPassword';
  static const String bankInfo = '/bankInfo';
  static const String signUpBuisness = '/signUpBuisness';
  static const String signUpBuisnessExtra = '/signUpBuisnessExtra';
  static const String signUpPersonal = '/signUpPersonal';
  static const String signUpPersonalExtra = '/signUpPersonalExtra';
  static const String start = '/start';
  static const String payment = '/payment';
  static const String createStory = '/createStory';
  static const String search = '/search';
  static const String setting = '/setting';
  static const String profileInformation = '/profileInformation';
  static const String addressInformation = '/arofileInformation';
  static const String security = '/security';
  static const String subscriptions = '/subscriptions';
  static const String privacyPolicy = '/privacyPolicy';
  static const String termsAndConditions = '/termsAndConditions';
  static const String notifications = '/notifications';
  static const String imageShow = '/imageShow';
  static const String deactivateAccount = '/deactivateAccount';
  static const String postDetails = '/postDetails';
  static const String profile = '/profile';
  static const String reelDetails = '/reelDetails';
  static const String storyDetails = '/storyDetails';
  static const String mainPage = '/mainPage';
  static const String test = '/test';

  static Route? getRoutes(settings) {
    final arguments = settings.arguments;
    switch (settings.name) {
      case splashScreen:
        return PageTransition(
          child: const SplashScreen(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case mainPage:
        return PageTransition(
          child: MainPage(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case start:
        return PageTransition(
          child: const Start(),
          alignment: Alignment.topCenter,
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 250),
        );
      case home:
        return PageTransition(
          child: const Home(),
          alignment: Alignment.topCenter,
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 250),
        );
      case signUpMain:
        return PageTransition(
          child: const SignUpMain(),
          childCurrent: SubscribePage(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case otpVerification:
        return PageTransition(
          child: OTPVerification(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case subscribePage:
        return PageTransition(
          child: const SubscribePage(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case signIn:
        return PageTransition(
          child: const SignIn(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case forgetPassword:
        return PageTransition(
          child: const ForgetPassword(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case setNewPassword:
        return PageTransition(
          child: SetNewPassword(arguments: arguments),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case bankInfo:
        return PageTransition(
          child: BankInfo(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case signUpBuisness:
        return PageTransition(
          child: const SignUpBuisness(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case signUpBuisnessExtra:
        return PageTransition(
          child: const SignUpBusinessExtra(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case signUpPersonal:
        return PageTransition(
          child: const SignUpPersonal(),
          alignment: Alignment.topCenter,
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case signUpPersonalExtra:
        return PageTransition(
          child: const SignUpPersonalExtra(),
          alignment: Alignment.topCenter,
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case payment:
        return PageTransition(
          child: Payment(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case createStory:
        return PageTransition(
          child: CreateStory(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case search:
        return PageTransition(
          child: Search(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case setting:
        return PageTransition(
          child: Setting(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case profileInformation:
        return PageTransition(
          child: ProfileInformation(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case addressInformation:
        return PageTransition(
          child: AddressInformation(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case security:
        return PageTransition(
          child: Security(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case subscriptions:
        return PageTransition(
          child: Subscriptions(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case privacyPolicy:
        return PageTransition(
          child: PrivacyPolicy(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case termsAndConditions:
        return PageTransition(
          child: TermsAndConditions(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case notifications:
        return PageTransition(
          child: Notifications(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );

      case imageShow:
        return PageTransition(
          child: Imageshow(
            arguments: arguments,
          ),
          type: PageTransitionType.size,
          alignment: Alignment.center,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );

      case deactivateAccount:
        return PageTransition(
          child: const DeactivateAccount(),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case postDetails:
        return PageTransition(
          child: PostDetails(
            arguments: arguments,
          ),
          type: PageTransitionType.bottomToTop,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case profile:
        return PageTransition(
          child: Profile(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );

      case reelDetails:
        return PageTransition(
          child: ReelDetails(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case storyDetails:
        return PageTransition(
          child: StoryDetails(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      case test:
        return PageTransition(
          child: Test(
            arguments: arguments,
          ),
          type: PageTransitionType.fade,
          settings: settings,
          duration: const Duration(milliseconds: 350),
        );
      default:
        return null;
    }
  }
}

List<SingleChildWidget> getProviders() {
  return [
    BlocProvider(
      create: (context) {
        return LocalBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return StartPageBlocs()..add(Animate(320));
      },
    ),
    BlocProvider(
      create: (context) {
        return SignInBlocs()..add(Animate1(0));
      },
    ),
    BlocProvider(
      create: (context) {
        return SignUpBuisnessBlocs()
          ..add(SignUpBuisness_events.GetAllBusinessCategory());
      },
    ),
    BlocProvider(
      create: (context) {
        return SignUpPersonalBlocs();
      },
    ),
    BlocProvider(
      create: (context) {
        return BankInfoBlocs();
      },
    ),
    BlocProvider(
      create: (context) {
        return HomeBlocs();
      },
    ),
    BlocProvider(
      create: (context) {
        return SearchBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return SettingBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return SecurityBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return AddressInformationBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return ProfileInfoBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return ReportBloc();
      },
    ),
    BlocProvider(
      create: (context) {
        return PostBloc();
      },
    ),
  ];
}

class AppTextDirection {
  static TextDirection direction = TextDirection.rtl;
}

class AppLoginType {
  static const String Business = "BUSINESS";
  static const String Personal = "PERSONAL";
  static String type = "";
}

class IntArguments {
  int? OTPType;
  String? Hash;
  String? email;

  IntArguments({
    this.OTPType,
    this.Hash,
    this.email,
  });
}

class ReelsArguments {
  List<MediaModel>? Reels;
  PaginationModel? ReelsPagination;
  int? index;
  bool? isFromProfile;
  ReelsArguments({this.Reels, this.ReelsPagination, this.index, this.isFromProfile = false});
}

class PaymentArguments {
  PackageModel? package;
  PaymentArguments({this.package});
}

class BankArguments {
  PackageModel? package;
  BankModel? bank;
  BankArguments({this.package, this.bank});
}

class PostDetailsArguments {
  int? PostId;
  PostDetailsArguments({
    this.PostId,
  });
}

class ProfileArguments {
  int userId;
  bool fromMain;
  ProfileArguments({
    required this.userId,
    this.fromMain = false,
  });
}

class ImageArguments {
  List<AttachmentResModel>? imageList;
  String? image;
  int selected;
  ImageArguments({
    this.imageList,
    required this.selected,
    this.image,
  });
}

class FileArguments {
  XFile? pickedFile;
  PlatformFile? Info;
  String? mediaType;
  int? userId;
  List<UserModel>? users;
  int? currentIndex;
  FileArguments({
    this.pickedFile,
    this.Info,
    this.mediaType,
    this.userId,
    this.users,
    this.currentIndex,
  });
}

class SetNewPasswordArguments {
  String? Hash;
  String? code;

  SetNewPasswordArguments({
    this.Hash,
    this.code,
  });
}

class SubscriptionArguments {
  SubscriptionModel? subscription;
  List<PaymentInfoModel>? payments;
  SubscriptionArguments({
    this.subscription,
    this.payments,
  });
}

class SearchArguments {
  String? keyword;

  SearchArguments({
    this.keyword,
  });
}
