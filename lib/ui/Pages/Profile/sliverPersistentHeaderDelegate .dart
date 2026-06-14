import 'package:flutter/material.dart';

import '../../../constants/app_theme.dart';
import '../../../constants/assets.dart';

class CustomSliverHeaderDelegate extends SliverPersistentHeaderDelegate {
  final Widget child;
  final double minHeight;
  final double maxHeight;
  final Widget centerWidget;
  final Widget followWidget;
  final bool isAlwaysTransparent;

  CustomSliverHeaderDelegate({
    required this.child,
    required this.minHeight,
    required this.maxHeight,
    required this.centerWidget,
    required this.followWidget,
    required this.isAlwaysTransparent,
  });

  @override
  double get minExtent => minHeight;

  @override
  double get maxExtent => maxHeight;

  @override
  Widget build(BuildContext context, double shrinkOffset, bool overlapsContent) {
    // تحديد مدى التمرير للتبديل بين إظهار الصورة وعدم إظهارها
    bool isPinned = shrinkOffset >= (maxExtent - minExtent);
    return Container(
      color: (isPinned && isAlwaysTransparent == false) ? AppColors.appBarColorDark : Colors.transparent, // تغيير اللون بناءً على حالة التثبيت
      child: Stack(
        children: [
          child,
          // عرض الصورة فقط عندما يكون العنصر مثبتًا
          if (isPinned)
            Positioned(
              top: 35,
              right: 0,
              left: 0,
              child: UnconstrainedBox(
                  child: centerWidget),
            ),
          if (isPinned)
            Positioned(
              top: 40,
              right: 40,
              // left: 0,
              child: UnconstrainedBox(
                  child: followWidget),
            ),
        ],
      ),
    );
  }


  @override
  bool shouldRebuild(covariant CustomSliverHeaderDelegate oldDelegate) {
    return minHeight != oldDelegate.minHeight ||
        maxHeight != oldDelegate.maxHeight ||
        child != oldDelegate.child;
  }
}

// تعريف ScrollPhysics مخصصة
class StretchScrollPhysics extends ScrollPhysics {
  final double stretchOverscroll;

  StretchScrollPhysics({this.stretchOverscroll = 100.0, ScrollPhysics? parent})
      : super(parent: parent);

  @override
  StretchScrollPhysics applyTo(ScrollPhysics? ancestor) {
    return StretchScrollPhysics(
      stretchOverscroll: stretchOverscroll,
      parent: buildParent(ancestor),
    );
  }

  @override
  double applyPhysicsToUserOffset(ScrollMetrics position, double offset) {
    if (position.pixels < 0) {
      // تطبيق الشد عند السحب لأسفل
      return offset * (1 + stretchOverscroll / position.viewportDimension);
    }
    return super.applyPhysicsToUserOffset(position, offset);
  }
}
