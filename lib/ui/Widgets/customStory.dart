import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';

import '../../local_storage/shared_prefernce_services.dart';
import '../../routes.dart';

class CustomStory extends StatefulWidget {
  final UserModel user;
  CustomStory({
    required this.user,
    this.onTapIcon,
    this.isProfile,
    this.isPosts,
    this.removeAddIcon = false,
    this.size,

  });

  final VoidCallback? onTapIcon;
  final bool? isProfile;
  final bool? isPosts;
  final bool? removeAddIcon;
  final double? size;


  @override
  State<CustomStory> createState() => CustomStoryState();
}

class CustomStoryState extends State<CustomStory> {
  double storyDashLength = 0;
  double storyDashSpaceLength = 0;
  // List<double> _dashPattern = [];
  // @override
  // void initState() {
  //   int count = widget.user.stories!.length;
  //   if (count == 1) {
  //     _dashPattern = [190];
  //   } else if (count == 2) {
  //     _dashPattern = [43.5, 8, 87, 8, 43.5];
  //   } else if (count == 3) {
  //     _dashPattern = [43.5, 8, 55.3333, 8, 55.3333, 8, 11.8333];
  //   } else {
  //     if (count < 10) {
  //       storyDashSpaceLength = 8;
  //     } else if (count < 15) {
  //       storyDashSpaceLength = 7;
  //     } else if (count < 20) {
  //       storyDashSpaceLength = 6;
  //     } else if (count < 25) {
  //       storyDashSpaceLength = 5;
  //     } else if (count < 40) {
  //       storyDashSpaceLength = 4;
  //     } else if (count < 60) {
  //       storyDashSpaceLength = 3;
  //     } else {
  //       storyDashSpaceLength = 2;
  //     }
  //     storyDashLength = (190 - (count * storyDashSpaceLength)) / count;
  //     _dashPattern = [storyDashLength, storyDashSpaceLength];
  //   }
  //   super.initState();
  // }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          children: [
             GradientIconBorder(imageUrl: widget.user.avatar!, storyCount : widget.user.story_count ?? 0, isProfile : widget.isProfile, isPosts : widget.isPosts, size: widget.size ?? 65),
            if ((widget.user.id == LocalStorageService().loadUserModel()?.id) && (LocalStorageService().loadUserModel()?.type == AppLoginType.Business) && widget.removeAddIcon == false)
            Positioned(
              bottom: 0,
              right: 0,
              child: GestureDetector(
                onTap: widget.onTapIcon ?? () {},
                child: Container(
                  width: 20,
                  height: 20,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.newFont,
                  ),
                  child: Icon(
                    Icons.add,
                    size: 16,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
        if(widget.isProfile == false)...[
        (widget.user.name!.length > 10)
            ? Container(
          width: 56,
          child: Text(
            widget.user.name!,
            style: TextStyle(
                fontWeight: FontWeight.w600,
                fontSize: 12,
                overflow: TextOverflow.ellipsis),
          ),
        )
            : Text(
          widget.user.name!,
          style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 12,
              overflow: TextOverflow.ellipsis),
        ),
        ]
      ],
    );
  }
}

class ColorfulBorderPainter extends CustomPainter {
  final LinearGradient gradient;
  final double strokeWidth;

  ColorfulBorderPainter({
    required this.gradient,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..shader = gradient.createShader(Rect.fromLTWH(0, 0, size.width, size.height))
      ..strokeCap = StrokeCap.round;

    final radius = size.width / 2;
    final center = Offset(size.width / 2, size.height / 2);

    // Draw a circle with gradient
    canvas.drawCircle(center, radius - strokeWidth / 2, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}


class GradientIconBorder extends StatelessWidget {
  final String imageUrl;
  final double size;
  final int storyCount ;
  final bool? isProfile;
  final bool? isPosts;

  GradientIconBorder({
    required this.imageUrl,
    this.size = 65.0,
    this.storyCount = 0 ,
    this.isProfile,
    this.isPosts,

  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: CustomPaint(
        painter: ColorfulBorderPainter(
          gradient: LinearGradient(
            colors: (isProfile == false)
                ? [Colors.pink, Colors.orange, Colors.yellow]
                : (storyCount > 0 && isProfile == true && isPosts == true)
                ? [Colors.pink, Colors.orange, Colors.yellow]
                : (storyCount > 0 && isProfile == true)
                ? [Colors.pink, Colors.orange, Colors.yellow]
                : [Colors.transparent, Colors.transparent, Colors.transparent],
            // colors: [Colors.pink, Colors.orange, Colors.yellow],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          strokeWidth: 4.0,
        ),
        child: Container(
          width: size + 5,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.transparent,
            image: DecorationImage(
              image: NetworkImage(imageUrl),
              fit: BoxFit.cover,
            ),
          ),
        ),
      ),
    );
  }
}

void main() => runApp(MaterialApp(home: Scaffold(body: GradientIconBorder(imageUrl: 'https://example.com/image.jpg'))));
