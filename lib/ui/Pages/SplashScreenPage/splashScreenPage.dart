// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/routes.dart';
import 'package:video_player/video_player.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  late VideoPlayerController _controller;
  String? token;

  @override
  void initState() {
    super.initState();
    token = LocalStorageService().token;
    try {
    // تهيئة فيديو بلاير
    _controller = VideoPlayerController.asset("assets/splash_video.mp4")
      ..initialize().then((_) {
        setState(() {
          _controller.play();
          Future.delayed(Duration(milliseconds: 6500)).then((value) {
            _navigateToNextScreen();
          });
        });
      });
    } catch (e) {
      print("salek video ${e}");
    }

    // _controller.addListener(() {
    //   if (_controller.value.position == _controller.value.duration) {
    //     _navigateToNextScreen();
    //   }
    // });

    // salek statusBar color
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      // statusBarColor: AppColors.appBarColorDark,
      statusBarIconBrightness: Brightness.light,
    ));
  }

  void _navigateToNextScreen() {
    if (token == null) {
      Navigator.pushReplacementNamed(context, Routes.start);
    } else {
      Navigator.pushReplacementNamed(context, Routes.mainPage);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // خلفية الفيديو
          SizedBox.expand(
            child: _controller.value.isInitialized
                ? AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            )
                : const Center(child: CircularProgressIndicator()),
          ),
        ],
      ),
    );
  }
}
