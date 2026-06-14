import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:shimmer/shimmer.dart';

class SkeletonLoading extends StatefulWidget {
  final Widget? baseWidget;
  final int? type;
  final double? w;
  final double? h;
  final double? r;
  const SkeletonLoading(
      {Key? key, this.baseWidget, this.type, this.w, this.h, this.r})
      : super(key: key);

  @override
  _SkeletonLoadingState createState() => _SkeletonLoadingState();
}

class _SkeletonLoadingState extends State<SkeletonLoading> {
  @override
  Widget build(BuildContext context) {
    var mdw = MediaQuery.of(context).size.width;
    bool isArabic = LocalStorageService().language == 'ar';
    return Shimmer.fromColors(
      direction: isArabic ? ShimmerDirection.rtl : ShimmerDirection.ltr,
      baseColor: AppColors.lightGrey1,
      highlightColor: AppColors.homeBackGround,
      period: Duration(milliseconds: 1000),
      child: box(mdw),
    );
  }

  Widget box(mdw) {
    if (widget.baseWidget != null) {
      return widget.baseWidget!;
    } else if (widget.type == 1) {
      return Container(
        width: widget.w ?? mdw,
        height: widget.h ?? 165,
        decoration: BoxDecoration(
            color: AppColors.lightGrey,
            borderRadius: BorderRadius.circular(widget.r ?? 10)),
      );
    } else
      return Container();
  }
}
