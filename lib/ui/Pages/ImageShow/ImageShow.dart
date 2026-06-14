// ignore_for_file: must_be_immutable

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ImageShow/videoShow.dart';
import 'package:page_view_dot_indicator/page_view_dot_indicator.dart';

class Imageshow extends StatefulWidget {
  ImageArguments arguments;
  Imageshow({super.key, required this.arguments});
  @override
  State<Imageshow> createState() => _ImageshowState();
}

class _ImageshowState extends State<Imageshow> {
  late int selectedPage;
  late final PageController _pageController;

  @override
  void initState() {
    selectedPage = widget.arguments.selected;
    _pageController = PageController(initialPage: selectedPage);

    super.initState();
  }

  bool isArabic = LocalStorageService().language == 'ar';
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.whiteColor,
      body: GestureDetector(
        onVerticalDragUpdate: (details) {
          double velocity = details.delta.dy;
          if (velocity < 15) {
            Navigator.pop(context);
          }
        },
        child: Stack(
          children: [
            if (widget.arguments.image != null)
              Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  color: AppColors.blackColor,
                ),
                child: widget.arguments.imageList!.length > 0
                    ? InteractiveViewer(
                        panEnabled: false, // Set it to false
                        boundaryMargin: EdgeInsets.all(100),
                        minScale: 0.5,
                        maxScale: 2,
                        child: CachedNetworkImage(
                            progressIndicatorBuilder:
                                (context, url, progress) => Center(
                                      child: CircularProgressIndicator(
                                        color: AppColors.font,
                                      ),
                                    ),
                            errorWidget: (context, url, error) => Container(),
                            fit: BoxFit.contain,
                            imageUrl: widget.arguments.image ?? ''),
                      )
                    : Container(),
              ),
            if (widget.arguments.imageList != null)
              PageView.builder(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() {
                    selectedPage = page;
                  });
                },
                itemBuilder: (context, index) {
                  return Container(
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                      color: AppColors.blackColor,
                    ),
                    child: widget.arguments.imageList!.length > 0
                        ? widget.arguments.imageList![index].type == "VIDEO"
                            ? VideoShowWidget(
                                attachment: widget.arguments.imageList![index],
                                isPaused: false,
                              )
                            : InteractiveViewer(
                                panEnabled: false, // Set it to false
                                boundaryMargin: EdgeInsets.all(100),
                                minScale: 0.5,
                                maxScale: 2,
                                child: CachedNetworkImage(
                                    progressIndicatorBuilder:
                                        (context, url, progress) => Center(
                                              child: CircularProgressIndicator(
                                                color: AppColors.font,
                                              ),
                                            ),
                                    errorWidget: (context, url, error) =>
                                        Container(),
                                    fit: BoxFit.contain,
                                    imageUrl: widget.arguments.imageList![index]
                                            .asset ??
                                        ''),
                              )
                        : Container(),
                  );
                },
                itemCount: widget.arguments.imageList!.length,
              ),
            if (widget.arguments.imageList != null)
              Visibility(
                visible: widget.arguments.imageList!.length > 1,
                child: Positioned(
                  bottom: 50,
                  child: PageViewDotIndicator(
                    currentItem: selectedPage,
                    count: widget.arguments.imageList!.length,
                    unselectedColor: AppColors.darkGrey,
                    selectedColor: AppColors.font,
                    duration: const Duration(milliseconds: 200),
                    boxShape: BoxShape.rectangle,
                    borderRadius: BorderRadius.circular(6),
                    onItemClicked: (index) {
                      _pageController.animateToPage(
                        index,
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeInOut,
                      );
                    },
                    size: Size(20, 6),
                    unselectedSize: Size(6, 6),
                  ),
                ),
              ),
            Positioned(
              left: !isArabic ? 10 : null,
              top: 50,
              right: !isArabic ? null : 10,
              child: InkWell(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Icon(
                  Icons.arrow_back_ios_new_rounded,
                  size: 34,
                  color: AppColors.whiteColor,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
