import 'dart:math';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/ui/Widgets/reel/video_item_config.dart';
import 'package:video_player/video_player.dart';
import 'package:visibility_detector/visibility_detector.dart';

class VideoShowWidget extends StatefulWidget {
  final bool isPaused;
  final bool fromProfile;
  final void Function()? videoEnded;
  final VideoItemConfig config;
  final AttachmentResModel attachment;
  final Widget? customVideoInfoWidget;
  const VideoShowWidget(
      {required this.attachment,
        this.config = const VideoItemConfig(
            loop: true,
            itemLoadingWidget: CircularProgressIndicator(),
            autoPlayNextVideo: true),
        required this.isPaused,
        this.fromProfile = false,
        this.customVideoInfoWidget,
        this.videoEnded});

  @override
  State<StatefulWidget> createState() => _VideoShowWidgetState();
}

class _VideoShowWidgetState extends State<VideoShowWidget> {
  late VideoPlayerController? _videoPlayerController;
  bool initialized = false;
  bool actualDisposed = false;
  bool isEnded = false;

  bool isArabic = LocalStorageService().language == 'ar';
  String firstHalf = "";
  String secondHalf = "";
  bool flag = true;

  @override
  void initState() {
    super.initState();
    _initVideoController();
  }

  @override
  Widget build(BuildContext context) {
    // Pause and play video according to the state
    if (!widget.isPaused) {
      _pauseAndPlayVideo();
    }

    return Center(
      child: Stack(
        children: [
          _renderPortraitVideo(),
          _renderVideoInfo(),
          if (!widget.isPaused) _ControlsOverlay(controller: _videoPlayerController!, onCancel: () {
            Navigator.pop(context);
          },),
        ],
      ),
    );
  }

  @override
  void dispose() {
    if (initialized && _videoPlayerController != null) {
      _videoPlayerController!.removeListener(_videoListener);
      _videoPlayerController!.dispose();
      _videoPlayerController = null;
    }

    actualDisposed = true;
    super.dispose();
  }

  void _initVideoController() {
    if (widget.attachment.asset == null) return;
    // Init video from network url

    Uri uri = Uri.parse(widget.attachment.asset!);
    String auth = uri.authority;
    var unencodedPath = uri.path;

    _videoPlayerController =
        VideoPlayerController.networkUrl(Uri.https(auth, unencodedPath));

    _videoPlayerController!.addListener(_videoListener);

    _videoPlayerController!.initialize().then((_) {
      if (widget.fromProfile == true) {
        _videoPlayerController?.setVolume(0); // Disable the sound
      }

      if (mounted) {
        setState(() {
          _videoPlayerController!.setLooping(widget.config.loop);
          initialized = true;

          // Auto-play if not paused
          if (!widget.isPaused) {
            _videoPlayerController!.play();
          }
        });
      }
    });
  }

  void _videoListener() {
    if (!initialized) return;

    if (_videoPlayerController?.value.position != null &&
        _videoPlayerController?.value.duration != null) {
      if (_videoPlayerController!.value.position >=
          _videoPlayerController!.value.duration) {
        if (widget.config.autoPlayNextVideo &&
            widget.videoEnded != null &&
            !isEnded) {
          isEnded = true;
          widget.videoEnded!();
        }
      }
    }
  }

  void _pauseAndPlayVideo() {
    if (initialized && _videoPlayerController != null) {
      if (!widget.isPaused && initialized) {
        _videoPlayerController?.play().then((value) {});
      } else {
        _videoPlayerController?.pause().then((value) {});
      }
    }
  }

  Widget _renderPortraitVideo() {
    if (!initialized) {
      return Stack(
        children: [
          Positioned.fill(
            child: CachedNetworkImage(
              imageUrl: widget.attachment.preview ?? "",
              errorWidget: (context, url, error) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.font,
                  ),
                );
              },
              fit: BoxFit.contain,
              alignment: Alignment.center,
            ),
          ),
          Center(
            child: Container(
              height: widget.fromProfile ? 33 : 66,
              width: widget.fromProfile ? 33 : 66,
              decoration: BoxDecoration(
                color: AppColors.blackColor.withOpacity(0.4),
                borderRadius: BorderRadius.all(Radius.circular(40)),
              ),
            ),
          ),
          // Center(
          //   child: Icon(
          //     Icons.play_circle_outline,
          //     color: AppColors.whiteColor.withOpacity(0.8),
          //     size: widget.fromProfile ? 40 : 80,
          //   ),
          // ),
        ],
      );
    }

    if (_videoPlayerController == null) {
      return Center(
        child: CircularProgressIndicator(
          color: AppColors.font,
        ),
      );
    }

    return Container(
      width: MediaQuery.of(context).size.width,
      height: MediaQuery.of(context).size.height,
      child: VisibilityDetector(
        onVisibilityChanged: _handleVisibilityDetector,
        key: Key('key_${widget.attachment.hashCode}'),
        child: AspectRatio(
          aspectRatio: _videoPlayerController!.value.aspectRatio,
          // salek fix video full screen
          child: Column(
            children: [
              Expanded(child: VideoPlayer(_videoPlayerController!)),
               VideoProgressIndicator(
                 _videoPlayerController!,
                 allowScrubbing: true,
                 colors: VideoProgressColors(
                   playedColor: AppColors.redColor,
                   backgroundColor: AppColors.fontDark,
                 ),
               ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _renderVideoInfo() {
    double w = MediaQuery.of(context).size.width;
    double h = MediaQuery.of(context).size.height;
    return Container(
      width: w,
      height: h,
      child: widget.customVideoInfoWidget != null
          ? widget.customVideoInfoWidget
          : Container(),
    );
  }

  void _handleVisibilityDetector(VisibilityInfo info) {
    if (info.visibleFraction == 0) {
      if (!actualDisposed && !widget.isPaused && initialized) {
        if (_videoPlayerController != null) {
          _videoPlayerController?.pause().then((value) {});
        }
      }
    } else {
      if (!widget.isPaused) {
        _videoPlayerController?.play().then((value) {});
      }
    }
  }
}

class _ControlsOverlay extends StatelessWidget {
  const _ControlsOverlay({required this.controller, required this.onCancel});

  final VideoPlayerController controller;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: <Widget>[
        AnimatedSwitcher(
            duration: const Duration(milliseconds: 50),
            reverseDuration: const Duration(milliseconds: 200),
            child: const SizedBox.shrink()),
        GestureDetector(
          onTap: () {
            controller.value.isPlaying ? controller.pause() : controller.play();
          },
          child: Container(
            color: Colors.transparent,
            child: Center(
              // salek cancellation  added
              child: GestureDetector(
                onTap: () {
                  Navigator.pop(context);
                },
                child: Icon(
                  controller.value.isPlaying
                      ? null
                      : Icons.cancel_outlined,
                  size: 60.0,
                  color: Colors.white.withOpacity(0.8),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
