// ignore_for_file: empty_catches

import 'package:event_bus/event_bus.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/firebase_options.dart';
import 'package:hashi/local_storage/bloc/local_bloc.dart';
import 'package:hashi/local_storage/bloc/local_state.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Background_sevice/back_service.dart';
import 'package:hashi/main_sdk/apis/FirebaseApi/FirebaseApi.dart';
import 'package:hashi/routes.dart';
import 'package:workmanager/workmanager.dart';

var eventBus = EventBus();

Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  print("Handling a background message: ${message.messageId}");
}

Future<void> _firebaseMessagingForegroundHandler() async {
  FirebaseMessaging.onMessage.listen((event) {

  });
}
void main() async {
  //HttpOverrides.global = new MyHttpOverrides();
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  try {
    await LocalStorageService.getInstance();
    AppLoginType.type = LocalStorageService().loginType ?? '';
  } catch (e) {}
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
  FirebaseApi().initNotificaions();
  _firebaseMessagingForegroundHandler();
  await Workmanager().initialize(callbackDispatcher);
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  // salek statusBar color
  SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
    // statusBarColor: AppColors.appBarColorDark,
    statusBarIconBrightness:
        Brightness.dark,
  ));

  Stripe.publishableKey =
      "pk_test_51O0mhyFahSrsQn0g5gmyxxIyUadw7oZ9NurqhZIEOq00MBot9BicYZ55JaPJZ3uHscXvlPNOCN4ZKzilDcG2Mm5C00bbTmqWFT";
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: getProviders(),
      child: ScreenUtilInit(
        builder: (context, child) {
          return BlocBuilder<LocalBloc, ChangeLocalState>(
            builder: (context, state) {
              return MaterialApp(
                debugShowCheckedModeBanner: false,
                title: 'ْXtent',
                theme: themeData(),

                localizationsDelegates: const [
                  AppLocale.delegate,
                  GlobalMaterialLocalizations.delegate,
                  GlobalWidgetsLocalizations.delegate
                ],
                locale: Locale(LocalStorageService().language ?? 'en'),
                //Locale("en", ""),
                //Locale(LocalStorageService().language ?? 'en', ""),
                supportedLocales: const [
                  Locale("ar", ""),
                  Locale("en", ""),
                ],
                onGenerateRoute: Routes.getRoutes,
                initialRoute: Routes.splashScreen,
              );
            },
          );
        },
      ),
    );
  }
}
