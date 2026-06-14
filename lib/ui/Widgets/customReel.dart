import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:video_player/video_player.dart';

import '../../constants/assets.dart';
// import 'package:video_thumbnail/video_thumbnail.dart';

class CustomReel extends StatefulWidget {
  final MediaModel reel;
  final bool isGridView;
  final Duration playDuration;

  CustomReel({
    required this.reel,
    this.isGridView = false,
    // salek set Duration to 0
    this.playDuration = const Duration(seconds: 0)
  });

  @override
  State<CustomReel> createState() => CustomReelState();
}

class CustomReelState extends State<CustomReel> {
  VideoPlayerController? _controller;

  String? fileName = null;
  // generateThumbnail() async {
  //   // fileName = await VideoThumbnail.thumbnailFile(
  //   //   video: widget.reel.attachments![0].asset!,
  //   //   thumbnailPath: (await getTemporaryDirectory()).path,
  //   //   imageFormat: ImageFormat.PNG,
  //   // );
  //   if (mounted) {
  //     setState(() {});
  //   }
  // }

  @override
  void initState() {
    // generateThumbnail();
    super.initState();

    Uri uri = Uri.parse(widget.reel.attachments![0].preview!);
    String auth = uri.authority;
    var unencodedPath = uri.path;
    _controller =
    VideoPlayerController.networkUrl(Uri.https(auth, unencodedPath))
      ..initialize().then((_) {
        setState(() {}); // salek Update the state to show the video
        _controller?.play();
        // _controller?.setVolume(0); //salek Disable the sound
        Future.delayed(widget.playDuration, () {
          if (mounted) {
            _controller?.pause();
          }
        });
      });
  }

  @override
  void dispose() {
    super.dispose();
    _controller?.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return widget.isGridView
        ? Column(
          children: [
            Expanded(
              child: Container(
                height: 290,
                width: 200,
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(width: 0, color: AppColors.lightGrey),
                ),
                child: Stack(
                  children: [
                    _controller != null && _controller!.value.isInitialized
                        ? VideoPlayer(_controller!)
                        : CachedNetworkImage(
                      imageUrl: widget.reel.attachments![0].poster ?? '',
                      fit: BoxFit.cover,
                      height: double.infinity,
                      width: double.infinity,
                      alignment: Alignment.center,
                    ),
                    Positioned.fill(
                      child: Container(
                        color: AppColors.blackColor.withOpacity(0.1),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(width: 3,),
                SvgIcon(SvgIcons.eyeIcon,
                  size: 26,
                ),
                Text(
                  widget.reel.views_count == null
                      ? ''
                      : widget.reel.views_count.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.blackColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                Spacer(),
                SvgIcon(SvgIcons.liked,
                  size: 26,
                ),
                Text(
                  widget.reel.likes_count == null
                      ? ''
                      : widget.reel.likes_count.toString(),
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.blackColor,
                    fontWeight: FontWeight.w400,
                  ),
                ),
                SizedBox(width: 3,),
              ],
            )
          ],
        )
        : Container(
            height: 290,
            width: 200,
            clipBehavior: Clip.hardEdge,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: Border.all(width: 0, color: AppColors.lightGrey),
            ),
            child: Stack(
              children: [
                _controller != null && _controller!.value.isInitialized
                    ? VideoPlayer(_controller!)
                    : CachedNetworkImage(
                  imageUrl: widget.reel.attachments![0].poster ?? '',
                  fit: BoxFit.cover,
                  height: double.infinity,
                  width: double.infinity,
                  alignment: Alignment.center,
                ),
                Positioned.fill(
                  child: Container(
                    color: AppColors.blackColor.withOpacity(0.1),
                  ),
                ),
                Positioned(
                    bottom: 2,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.play_arrow_outlined,
                          size: 26,
                          color: AppColors.whiteColor,
                        ),
                        Text(
                          widget.reel.views_count == null
                              ? ''
                              : widget.reel.views_count.toString(),
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.whiteColor,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        /*
                  Container(
                    clipBehavior: Clip.hardEdge,
                    margin: EdgeInsets.only(left: 14, bottom: 14, right: 5),
                    width: 55,
                    height: 55,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(30),
                      color: AppColors.whiteColor,
                    ),
                    child: CircleAvatar(
                      backgroundColor: AppColors.homeBackGround,
                      child: SizedBox(
                        height: 55,
                        width: 55,
                        child: CircleAvatar(
                            backgroundColor: AppColors.lightGrey1,
                            radius: 27.5,
                            child: CachedNetworkImage(
                              imageUrl: widget.reel.user!.avatar!,
                              fit: BoxFit.cover,
                            )
                            //Image.asset(Assets.company),
                            ),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.reel.user!.name!,
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.whiteColor,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        widget.reel.content ?? '',
                        style: TextStyle(
                            fontSize: 12,
                            color: AppColors.lightGrey,
                            fontWeight: FontWeight.w600),
                      )
                    ],
                  )
                */
                      ],
                    ))
              ],
            ),
          );
  }
}
