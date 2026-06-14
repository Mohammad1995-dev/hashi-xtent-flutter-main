import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:video_player/video_player.dart';
// import 'package:video_thumbnail/video_thumbnail.dart';

class CustomVideoView extends StatefulWidget {
  final File video;
  CustomVideoView({
    required this.video,
  });

  @override
  State<CustomVideoView> createState() => CustomVideoViewState();
}

class CustomVideoViewState extends State<CustomVideoView> {
  VideoPlayerController? _controller;
  String? fileName = null;

  /*
   generateThumbnail() async {
   fileName = await VideoThumbnail.thumbnailFile(
     video: widget.reel.attachments![0].asset!,
     thumbnailPath: (await getTemporaryDirectory()).path,
     imageFormat: ImageFormat.PNG,
   );
     if (mounted) {
       setState(() {});
    }
    
 }
*/
  @override
  void initState() {
    // generateThumbnail();
    super.initState();
    _controller = VideoPlayerController.file(widget.video)
      ..initialize().then((_) {
        setState(() {}); //when your thumbnail will show.
      });
  }

  @override
  void dispose() {
    super.dispose();
    _controller!.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        border: Border.all(width: 0, color: AppColors.lightGrey),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: VideoPlayer(
              _controller!,
            ),
          ),
        ],
      ),
    );
  }
}
