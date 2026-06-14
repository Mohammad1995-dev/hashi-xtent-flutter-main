// ignore_for_file: must_be_immutable, unused_field
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ReelDetails/bloc/reel_event.dart';
import 'package:hashi/ui/Pages/ReelDetails/videoItem.dart';
import 'package:video_player/video_player.dart';

import 'bloc/reel_bloc.dart';
import 'bloc/reel_state.dart';

class ReelDetails extends StatefulWidget {
  ReelsArguments arguments;
  ReelDetails({super.key, required this.arguments});

  @override
  State<ReelDetails> createState() => _ReelDetailsState();
}

class _ReelDetailsState extends State<ReelDetails> {
  VideoPlayerController? _controller;
  String path = "";
  bool isVideo = false;
  bool isVideoInitialized = false;
  bool isFollow = false;
  bool formatError = true;
  bool isArabic = LocalStorageService().language == 'ar';
  late Timer _timer;
  int _page = 1;
  bool postCommentsTimer = true; // تأكد من تغيير هذه القيمة وفقًا لاحتياجاتك
  int secondsNew = 1000;
  int _currentPage = 0;

  /// Page is on turning or off, use to check how much percent the next video will render and play
  ///
  bool _isOnPageTurning = false;
  Timer? _initializationTimer; // تعريف المؤقت
  late UserModel currentUser;
  late final ReelBloc _bloc;
  int editId = 0;
  late PageController _pageController;
  double currentPageIndex = 0.0;
  @override
  void initState() {
    UserModel? loadedUser = LocalStorageService().loadUserModel();
    if (loadedUser != null) {
      currentUser = loadedUser;
    } else {

    }
    _bloc = ReelBloc();
    // _timer = Timer.periodic(Duration(milliseconds: secondsNew), (Timer t) {
    //   if (postCommentsTimer) {
        _bloc.add(getReels(
            context, _page, widget.arguments.Reels,widget.arguments.isFromProfile ??  false));
      //   _page++;
      // }
    // });
    if (widget.arguments.Reels != null) {
      _pageController = PageController(
        initialPage: widget.arguments.index ?? 0
      );
    } else
      _pageController = PageController();
    _pageController.addListener(() {
      isVideoInitialized = false;
      _scrollListener();
    });
    super.initState();
  }
  void _startInitializationTimer() {
    // إلغاء المؤقت الحالي إذا كان موجودًا
    if (_initializationTimer != null && _initializationTimer!.isActive) {
      _initializationTimer!.cancel();
    }

    // تشغيل مؤقت جديد
    _initializationTimer = Timer(const Duration(milliseconds: 1300), () {
      setState(() {
        isVideoInitialized = true; // تحديث القيمة بعد انتهاء التأخير
      });
    });
  }

  void _cancelInitializationTimer() {
    // إلغاء المؤقت
    if (_initializationTimer != null && _initializationTimer!.isActive) {
      _initializationTimer!.cancel();
    }
  }
  void _scrollListener() {
    if (_isOnPageTurning &&
        _pageController.page == _pageController.page?.roundToDouble()) {
      setState(() {
        isVideoInitialized = false;
        _currentPage = (_pageController.page?.toInt()) ?? 0;
        _isOnPageTurning = false;
        _startInitializationTimer();
      });
    } else if (!_isOnPageTurning &&
        _currentPage.toDouble() != _pageController.page) {
      if ((_currentPage.toDouble() - (_pageController.page ?? 0).toDouble()).abs() > 0.7)
      {
        setState(() {
          _isOnPageTurning = true;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    if (_controller != null) {
      _controller?.pause(); // إيقاف الفيديو
      _controller?.dispose();
    }
    _cancelInitializationTimer();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: BlocProvider.value(
          value: _bloc, //widget.arguments.Reels
          child: BlocBuilder<ReelBloc, ReelState>(
            builder: (context, state) {
              // if(state.ReelsPagination?.next_page==null&&state.ReelsPagination!=null){
              //   postCommentsTimer = false;
              // }
              // state.ReelsPagination = widget.arguments.ReelsPagination;

              if (state.currentState == StateEnum.loading)
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.font,
                  ),
                );
              if (state.Reels.length == 0)
                return Stack(
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Center(
                          child: SizedBox(
                              width: 180,
                              child: Image.asset(Assets.newsFeedIsEmpty)),
                        ),
                        Text(
                          getLang(context, LangKey.NoReels),
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                        Text(
                          getLang(context,
                              LangKey.ThereIsNoDataOnThisListTryAgainLater),
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w400,
                              color: AppColors.lightGrey),
                        ),
                      ],
                    ),
                    Positioned(
                      left: !isArabic ? 10 : null,
                      top: 50,
                      right: !isArabic ? null : 10,
                      child: IconButton(
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                        icon: SvgIcon(
                          isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
                          size: 34,
                        ),
                      ),
                    )
                  ],
                );
              else
                return PageView.builder(
                    physics: isVideoInitialized
                        ? BouncingScrollPhysics()
                        : NeverScrollableScrollPhysics(), // تحكم في التمرير بناءً على حالة الفيديو
                    onPageChanged: (value) {
                      state.ReelCommentsState = StateEnum.start;
                      if (value >= state.Reels.length - 2) {
                        if (state.ReelsPagination != null &&
                            state.ReelsPagination?.next_page != null) {
                          state.currentState = StateEnum.start;
                          _bloc.add(getReels(context,
                              state.ReelsPagination?.next_page ?? 0, state.Reels,widget.arguments.isFromProfile ??  false));
                        }
                      }
                    },
                    controller: _pageController,
                    scrollDirection: Axis.vertical,
                    itemCount: state.Reels.length,
                    itemBuilder: (context, index) {
                      return VideoItemWidget(
                          bloc: _bloc,
                          state: state,
                          onVideoInitialized: (bool isInitialized) {
                            setState(() {
                              isVideoInitialized = isInitialized; // تحديث حالة الفيديو
                            });
                          },
                          reelInfo: state.Reels[index],
                          parentContext: context,
                          currentUser: currentUser,
                          /* optionsMyReel: optionsMy(context, state, index),*/
                          pageIndex: index,
                          currentPageIndex: _currentPage,
                          isPaused: _isOnPageTurning);
                    });
            },
          ),
        ),
      ),
    );
  }
}
