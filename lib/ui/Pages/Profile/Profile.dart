// ignore_for_file: must_be_immutable

import 'dart:async';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/Share.dart';
import 'package:hashi/constants/Tag.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/attachments_res_model.dart';
import 'package:hashi/main_sdk/apis/user/days.dart';
import 'package:hashi/main_sdk/apis/user/linksTypes.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/ImageShow/videoShow.dart';
import 'package:hashi/ui/Pages/Profile/bloc/profile_bloc.dart';
import 'package:hashi/ui/Pages/Profile/sliverPersistentHeaderDelegate%20.dart';
import 'package:hashi/ui/Widgets/FollowList/FollowList.dart';
import 'package:hashi/ui/Widgets/InteractiveList/InteractiveList.dart';
import 'package:hashi/ui/Widgets/OptionsPublic/OptionsPublic.dart';
import 'package:hashi/ui/Widgets/customBuisnessIcon.dart';
import 'package:hashi/ui/Widgets/customDottedDivider.dart';
import 'package:hashi/ui/Widgets/customPost.dart';
import 'package:hashi/ui/Widgets/customReel.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';
import 'package:hashi/ui/Widgets/custon_dialog_box.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../constants/events.dart';
import '../../../main.dart';
import '../../Widgets/customStory.dart';
import '../../Widgets/user_type_container/user_type_widget.dart';
import 'about_user_widget.dart';
import 'bloc/profile_event.dart';
import 'bloc/profile_state.dart';
import 'contact_widget.dart';
import 'map_location_widget.dart';

class Profile extends StatefulWidget {
  ProfileArguments arguments;

  Profile({super.key, required this.arguments});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final ScrollController _scrollController = ScrollController();

  bool pinned = true;
  int selectedCategory = 0;
  late UserModel currentUser;
  List<Map<String, dynamic>> aboutList = [];
  List<Map<String, dynamic>> workingList = [
    {'name': '', 'value': ''},
    {'name': '', 'value': ''},
    {'name': '', 'value': ''},
    {'name': '', 'value': ''},
    {'name': '', 'value': ''},
    {'name': '', 'value': ''},
    {'name': '', 'value': ''},
  ];
  bool isArabic = LocalStorageService().language == 'ar';

  late final ProfileBloc _bloc;

  ScrollController MainScrollPosts = new ScrollController();
  ScrollController MainScrollReels = new ScrollController();
  ScrollController MainScrollGallery = new ScrollController();
  @override
  void initState() {
    _bloc = ProfileBloc();
    currentUser = LocalStorageService().loadUserModel()!;

    super.initState();
  }

  // salek

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void scrollToTop() {
    // تمرير العرض إلى أعلى الصفحة
    _scrollController.animateTo(
      _scrollController.position.minScrollExtent,
      duration: Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  double _calculateHeight(String? bio, BuildContext context) {
    if (bio == null || bio.isEmpty) {
      return 300; // قيمة افتراضية إذا كان النص فارغاً
    }

    final textSpan = TextSpan(
      text: bio,
      style: Theme.of(context).textTheme.bodySmall,
    );

    final textPainter = TextPainter(
      text: textSpan,
      textDirection: TextDirection.ltr,
      maxLines: null,
      textAlign: TextAlign.left,
    )..layout(maxWidth: MediaQuery.of(context).size.width);

    return textPainter.size.height + 300; // إضافة ارتفاع ثابت للصور أو العناصر الأخرى
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }
    double mdw = MediaQuery.of(context).size.width;

    //salek

    // إنشاء قائمة لتخزين الأحداث التي سيتم إضافتها إلى _bloc
    final blocEvents = [
      // LoadUserData(context, widget.arguments.userId, currentUser.id!),
      // // getReelsByUser(context, widget.arguments.userId, 1),
      // getPosts(context, widget.arguments.userId, currentUser.id!, 1),
      // getGallery(context, widget.arguments.userId, 1),
    ];

    // تحقق من نوع المستخدم قبل إضافة الأحداث الأخرى
    if (currentUser.type == AppLoginType.Business) {
      blocEvents.add(LoadUserData(context, widget.arguments.userId, currentUser.id!));
      blocEvents.add(getReelsByUser(context, widget.arguments.userId, 1));
      blocEvents.add(getPosts(context, widget.arguments.userId, currentUser.id!, 1));
      blocEvents.add(getGallery(context, widget.arguments.userId, 1));
    }else{
      blocEvents.add(LoadUserData(context, widget.arguments.userId, currentUser.id!));
      blocEvents.add(getPosts(context, widget.arguments.userId, currentUser.id!, 1));
      blocEvents.add(getGallery(context, widget.arguments.userId, 1));
    }

    // إضافة الأحداث إلى _bloc باستخدام حلقة for
    for (final event in blocEvents) {
      _bloc.add(event);
    }

    return BlocProvider.value(
      value: _bloc,
      child: BlocBuilder<ProfileBloc, ProfileState>(
        builder: (context, state) {
          if (state.currentState == StateEnum.loading) {
            return Container(
              color: AppColors.homeBackGround,
              child: Center(
                child: CircularProgressIndicator(
                  color: AppColors.font,
                ),
              ),
            );
          } else {
            final double expandedHeight = _calculateHeight(state.user?.bio, context);

            return Scaffold(
              backgroundColor: AppColors.homeBackGround,
              body:  RefreshIndicator(
                onRefresh: () async {
                  _bloc.add(RefreshLoadUserData(context, widget.arguments.userId, currentUser.id!));
                  // _bloc.add(getReelsByUser(context, widget.arguments.userId, 1));
                  // _bloc.add(getPosts(context, widget.arguments.userId, currentUser.id!, 1));
                  // _bloc.add(getGallery(context, widget.arguments.userId, 1));
                },
                child: Stack(
                   children: [
                     Positioned(
                       top: 0,
                       left: 0,
                       right: 0,
                       child: Container(
                         height: expandedHeight,
                         child: CachedNetworkImage(
                           imageUrl: state.user!.cover!,
                           fit: BoxFit.cover,
                           errorWidget: (context, url, error) {
                             return Container();
                           },
                         ),
                       ),
                     ),
                     // salek add black color added
                     Positioned(
                       top: 0,
                       left: 0,
                       right: 0,
                       child: Container(
                         height: expandedHeight,
                         decoration: BoxDecoration(
                           gradient: LinearGradient(
                             colors: [
                               Colors.transparent, // الشفافية الكاملة في الأعلى
                               AppColors.blackColor.withOpacity(0.8), // اللون الأسود مع شفافية أقل في الأسفل
                             ],
                             begin: Alignment.topCenter,
                             end: Alignment.bottomCenter,
                           ),
                         ),
                       ),
                     ),
                     Positioned(
                       top: 0.0,
                       left: 0,
                       right: 0,
                       bottom: 0,
                       child: Container(
                         color: AppColors.transparent,
                         child: CustomScrollView(
                           controller: _scrollController,
                           slivers: [
                             // if (!widget.arguments.fromMain)...[
                               SliverPersistentHeader(
                                 pinned: true,
                                 delegate: CustomSliverHeaderDelegate(
                                     isAlwaysTransparent: false,
                                   child: Container(
                                     color: AppColors.transparent,
                                     height: 100.0,
                                     padding: EdgeInsets.only(top: 35.0, left: 16.0, right: 16.0), // إضافة بعض الهوامش إذا لزم الأمر
                                     child: Row(
                                       mainAxisAlignment: MainAxisAlignment.start, // لضمان أن الأيقونة تكون في بداية السطر
                                       children: [
                                         if (!(widget.arguments.fromMain)) // شرط عرض الأيقونة
                                           IconButton(
                                             onPressed: () {
                                               Navigator.of(context).pop();
                                             },
                                             icon: SvgIcon(
                                               isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
                                               size: 28, // نفس الحجم المستخدم سابقاً
                                             ),
                                           ),
                                       ],
                                     ),
                                   ),
                                   minHeight: 80.0,
                                   maxHeight: 90.0,
                                   centerWidget: InkWell(
                                     onTap: () {
                                       scrollToTop();
                                     },
                                     child: CustomStory(
                                       size: 40,
                                       removeAddIcon: true,
                                       isProfile: true,
                                       user: state.user ?? UserModel(),
                                     ),
                                   ),
                                   followWidget:
                                     (state.user!.id != currentUser.id) ?
                                     InkWell(
                                     onTap: () {
                                       if (state.user!.following!) {
                                         showAlertDialog(context, state.user!);
                                       } else {
                                         //follow method
                                         _bloc.add(Follow(context, state.user!.id!, currentUser.id!),);
                                       }
                                     },
                                     child: Container(
                                       width: 90,
                                       margin: EdgeInsets.only(left: 5, right: 5),
                                       padding:
                                       EdgeInsets.only(top: 5, bottom: 5),
                                       decoration:
                                       BoxDecoration(
                                         color: state.user!.following!
                                             ? AppColors.transparent
                                             : AppColors.redColor,
                                         borderRadius:
                                         BorderRadius.circular(30),
                                         border:
                                         Border.all(color: state.user!.following!
                                             ? AppColors.whiteColor
                                             : AppColors.redColor),
                                       ),
                                       child: Row(
                                         mainAxisAlignment: MainAxisAlignment.center,
                                         children: [
                                           if(state.user!.following!)...[
                                             SizedBox(width: 5,)],
                                           Text(
                                             state.user!.following!
                                                 ? getLang(context, LangKey.Following)
                                                 : getLang(context, LangKey.Follow),
                                             style: TextStyle(
                                               color: AppColors.lightColor,
                                               fontWeight: FontWeight.w400,
                                               fontSize: 12,
                                             ),
                                           ),
                                           if(state.user!.following!)...[
                                             SizedBox(width: 2,),
                                             Icon(
                                               Icons.keyboard_arrow_down,
                                               color: AppColors.whiteColor,
                                               size: 18,
                                             ),
                                           ]
                                         ],
                                       ),
                                     ),
                                   ) : SizedBox.shrink(),
                                 ),
                               ),
                             // ],
                             SliverToBoxAdapter(
                               child: Column(
                                 children: [
                                   InkWell(
                                     onTap: () {
                                       Navigator.pushNamed(
                                         context,
                                         Routes.imageShow,
                                         arguments: ImageArguments(imageList: [
                                           AttachmentResModel(
                                               asset: state.user!.cover!,
                                               type: 'image'),
                                         ], selected: 0),
                                       );
                                     },
                                     child: Container(
                                       padding: EdgeInsets.symmetric(vertical: 5, horizontal: 24),
                                       color: AppColors.transparent,
                                       width: MediaQuery.of(context).size.width, // لضمان عرض مناسب
                                       child: Column(
                                         crossAxisAlignment: CrossAxisAlignment.start,
                                         children: [
                                           Row(
                                             children: [
                                               // salek story
                                               Padding(
                                                 padding: isArabic
                                                     ? EdgeInsets.only(top: 1, right: 1)
                                                     : EdgeInsets.only(top: 1, left: 1),
                                                 child: InkWell(
                                                   onTap: () {
                                                     optionsrofile(context, state.user!);
                                                   },
                                                   child: Stack(
                                                     children: [
                                                       CustomStory(
                                                         removeAddIcon: false,
                                                         isProfile: true,
                                                         onTapIcon: () {
                                                           if (currentUser.type != AppLoginType.Business)
                                                             return;
                                                           createStory(context);
                                                         } ,
                                                         user: state.user ?? UserModel(),
                                                       ),
                                                     ],
                                                   ),
                                                 ),
                                               ),

                                               SizedBox(width: 14),
                                               Column(
                                                 crossAxisAlignment: CrossAxisAlignment.start,
                                                 children: [
                                                   Text(
                                                     state.user!.name!,
                                                     style: TextStyle(
                                                       color: AppColors.lightColor,
                                                       fontWeight: FontWeight.w700,
                                                       fontSize: 16,
                                                     ),
                                                   ),
                                                   if (state.user!.type == AppLoginType.Business)
                                                     UserTypeContainer(isBusiness: true,)
                                                   else
                                                     UserTypeContainer(isBusiness: false,)
                                                 ],
                                               ),
                                             ],
                                           ),
                                           SizedBox(height: 8),
                                           Column(
                                             crossAxisAlignment:
                                             CrossAxisAlignment.start,
                                             children: [
                                               if (state.user!.bio != null &&
                                                   state.user!.bio != '') ...[
                                                 Text(
                                                   state.user!.bio ?? '',
                                                   maxLines: 3,
                                                   style: TextStyle(
                                                     color: AppColors.lightColor,
                                                     fontWeight: FontWeight.w600,
                                                     fontSize: 12,
                                                   ),
                                                 ),
                                                 SizedBox(height: 5),
                                               ],
                                               if (state.user!.type ==
                                                   AppLoginType.Business &&
                                                   state.user!.category != null)
                                                 Row(
                                                   crossAxisAlignment:
                                                   CrossAxisAlignment.start,
                                                   children: [
                                                     SvgIcon(
                                                       SvgIcons.category,
                                                       size: 14,
                                                     ),
                                                     SizedBox(width: 5),
                                                     Text(
                                                       state.user!.category == null
                                                           ? ''
                                                           : state.user!.category!
                                                           .title!,
                                                       style: TextStyle(
                                                         color:
                                                         AppColors.lightColor,
                                                         fontWeight:
                                                         FontWeight.w600,
                                                         fontSize: 12,
                                                       ),
                                                     ),
                                                   ],
                                                 ),
                                               SizedBox(height: 5),
                                               if (state.user!.country != null)
                                                 Row(
                                                   crossAxisAlignment:
                                                   CrossAxisAlignment.start,
                                                   children: [
                                                     SvgIcon(
                                                       SvgIcons.location,
                                                       size: 14,
                                                     ),
                                                     SizedBox(width: 5),
                                                     Text(
                                                       state.user!.country == null
                                                           ? ''
                                                           : isArabic
                                                           ? state
                                                           .user!
                                                           .country!
                                                           .name_ar! +
                                                           '_' +
                                                           state
                                                               .user!
                                                               .city!
                                                               .name_ar!
                                                           : state
                                                           .user!
                                                           .country!
                                                           .name_en! +
                                                           '_' +
                                                           state
                                                               .user!
                                                               .city!
                                                               .name_en!,
                                                       style: TextStyle(
                                                         color:
                                                         AppColors.lightColor,
                                                         fontWeight:
                                                         FontWeight.w600,
                                                         fontSize: 12,
                                                       ),
                                                     )
                                                   ],
                                                 ),
                                               Container(
                                                 // height: 100,
                                                 child: Padding(
                                                   padding: const EdgeInsets.only(
                                                     top: 14,
                                                     bottom: 14,
                                                   ),
                                                   child: Row(
                                                       crossAxisAlignment:
                                                       CrossAxisAlignment.end,
                                                       children: [
                                                         Column(
                                                           mainAxisAlignment:
                                                           MainAxisAlignment
                                                               .end,
                                                           crossAxisAlignment:
                                                           CrossAxisAlignment
                                                               .start,
                                                           children: [
                                                             Row(
                                                               children: [
                                                                 InkWell(
                                                                   onTap: () {
                                                                     FollowList(
                                                                         context,
                                                                         state
                                                                             .user!
                                                                             .id!,
                                                                         true,
                                                                         currentUser);
                                                                   },
                                                                   child: Column(
                                                                     crossAxisAlignment:
                                                                     CrossAxisAlignment
                                                                         .center,
                                                                     children: [
                                                                       Text(
                                                                         state
                                                                             .user!
                                                                             .following_count
                                                                             .toString(),
                                                                         style: TextStyle(
                                                                             color: AppColors
                                                                                 .lightColor,
                                                                             fontSize:
                                                                             16,
                                                                             fontWeight:
                                                                             FontWeight.w600),
                                                                       ),
                                                                       Text(
                                                                         getLang(
                                                                             context,
                                                                             LangKey
                                                                                 .Following),
                                                                         style:
                                                                         TextStyle(
                                                                           fontSize:
                                                                           10,
                                                                           color: AppColors
                                                                               .lightColor,
                                                                         ),
                                                                       ),
                                                                     ],
                                                                   ),
                                                                 ),
                                                                 SizedBox(
                                                                   width: 14,
                                                                 ),
                                                                 InkWell(
                                                                   onTap: () {
                                                                     FollowList(
                                                                         context,
                                                                         state
                                                                             .user!
                                                                             .id!,
                                                                         false,
                                                                         currentUser);
                                                                   },
                                                                   child: Column(
                                                                     crossAxisAlignment:
                                                                     CrossAxisAlignment
                                                                         .center,
                                                                     children: [
                                                                       Text(
                                                                         state
                                                                             .user!
                                                                             .followers_count
                                                                             .toString(),
                                                                         style: TextStyle(
                                                                             color: AppColors
                                                                                 .lightColor,
                                                                             fontSize:
                                                                             16,
                                                                             fontWeight:
                                                                             FontWeight.w600),
                                                                       ),
                                                                       Text(
                                                                         getLang(
                                                                             context,
                                                                             LangKey
                                                                                 .Followers),
                                                                         style:
                                                                         TextStyle(
                                                                           fontSize:
                                                                           10,
                                                                           color: AppColors
                                                                               .lightColor,
                                                                         ),
                                                                       ),
                                                                     ],
                                                                   ),
                                                                 )
                                                               ],
                                                             )
                                                           ],
                                                         ),
                                                         Spacer(),
                                                         Column(
                                                           children: [
                                                             if (state.user!.type == AppLoginType.Personal && state.user!.id == currentUser.id)...[
                                                               InkWell(
                                                                 onTap: () {
                                                                   Navigator.pushNamed(context, Routes.subscribePage);
                                                                 },
                                                                 child: Container(
                                                                     padding: EdgeInsets.only(top:2, bottom:2, left: 10, right: 10),
                                                                     decoration:
                                                                     BoxDecoration(
                                                                       color: AppColors.transparent,
                                                                       borderRadius:
                                                                       BorderRadius.circular(30),
                                                                       border: Border.all(color: AppColors.whiteColor,),
                                                                     ),
                                                                     child: Text(
                                                                       getLang(context, LangKey.Upgrade),
                                                                       textAlign: TextAlign.center,
                                                                       style: TextStyle(
                                                                         color: AppColors.lightColor,
                                                                         fontWeight: FontWeight.w700,
                                                                         fontSize: 18,
                                                                       ),
                                                                     )),
                                                               ),
                                                               SizedBox(height: 5,),
                                                             ],
                                                             if (state.user!.id == currentUser.id)
                                                               Container(
                                                                 margin: EdgeInsets.only(left: 14, right: 14),
                                                                 child:
                                                                 Row(
                                                                   children: [
                                                                     Container(
                                                                       padding: EdgeInsets.only(top:2, bottom:2, left: 5, right: 5),
                                                                       decoration:
                                                                       BoxDecoration(
                                                                         color: AppColors.transparent,
                                                                         borderRadius:
                                                                         BorderRadius.circular(30),
                                                                         border: Border.all(color: AppColors.lightColor,),
                                                                       ),
                                                                       child: InkWell(
                                                                         onTap: () {
                                                                           Navigator.pushNamed(context, Routes.profileInformation);
                                                                         },
                                                                         child: Text(
                                                                           getTrans(LangKey.editProfile),
                                                                           textAlign: TextAlign.center,
                                                                           style: TextStyle(
                                                                             color: AppColors.lightColor,
                                                                             fontWeight: FontWeight.w400,
                                                                             fontSize: 12,
                                                                           ),
                                                                         ),
                                                                       ),
                                                                     ),
                                                                     InkWell(
                                                                       onTap: () {
                                                                         Navigator.pushNamed(
                                                                             context,
                                                                             Routes
                                                                                 .setting)
                                                                             .then((value) =>
                                                                             loadDef(state
                                                                                 .user!));
                                                                         setState(() {});
                                                                       },
                                                                       child: Container(
                                                                         width: 30,
                                                                         margin: EdgeInsets.only(left: 5, right: 5),
                                                                         child: Image.asset(Assets.settings),
                                                                       ),
                                                                     ),
                                                                   ],
                                                                 ),
                                                               ),
                                                             if (state.user!.id != currentUser.id)
                                                               Row(
                                                                 children: [
                                                                   InkWell(
                                                                     onTap: () {
                                                                       if (state.user!.following!) {
                                                                         showAlertDialog(context, state.user!);
                                                                       } else {
                                                                         //follow method
                                                                         _bloc.add(Follow(context, state.user!.id!, currentUser.id!),);
                                                                       }
                                                                     },
                                                                     child: Container(
                                                                       width: 95,
                                                                       margin:
                                                                       EdgeInsets.only(left: 5, right: 5),
                                                                       padding:
                                                                       EdgeInsets.only(top: 5, bottom: 5, left: 3, right: 3),
                                                                       decoration:
                                                                       BoxDecoration(
                                                                         color: state.user!.following!
                                                                             ? AppColors.transparent
                                                                             : AppColors.redColor,
                                                                         borderRadius:
                                                                         BorderRadius.circular(30),
                                                                         border:
                                                                         Border.all(color: state.user!.following!
                                                                             ? AppColors.whiteColor
                                                                             : AppColors.redColor),
                                                                       ),
                                                                       child: Row(
                                                                         mainAxisAlignment: MainAxisAlignment.center,
                                                                         children: [
                                                                           if(state.user!.following!)...[
                                                                             SizedBox(width: 5,)],
                                                                           Text(
                                                                             state.user!.following!
                                                                                 ? getLang(context, LangKey.Following)
                                                                                 : getLang(context, LangKey.Follow),
                                                                             style: TextStyle(
                                                                               color: AppColors.lightColor,
                                                                               fontWeight: FontWeight.w400,
                                                                               fontSize: 12,
                                                                             ),
                                                                           ),
                                                                           if(state.user!.following!)...[
                                                                             SizedBox(width: 2,),
                                                                             Icon(
                                                                               Icons.keyboard_arrow_down,
                                                                               color: AppColors.whiteColor,
                                                                               size: 18,
                                                                             ),
                                                                           ]
                                                                         ],
                                                                       ),
                                                                     ),
                                                                   ),
                                                                   InkWell(
                                                                     onTap: () {
                                                                       showModalBottomSheet(
                                                                         context: context,
                                                                         backgroundColor: Colors.transparent,
                                                                         barrierColor: Colors.black.withOpacity(0.6),
                                                                         elevation: 0,
                                                                         isScrollControlled: true,
                                                                         constraints: BoxConstraints(
                                                                             minHeight: MediaQuery.sizeOf(context).height * 0.20, maxHeight: MediaQuery.sizeOf(context).height * 0.20),
                                                                         shape: RoundedRectangleBorder(
                                                                           borderRadius: BorderRadius.circular(15),
                                                                         ),
                                                                         builder:
                                                                             (context) {
                                                                           return BackdropFilter(
                                                                               filter: ImageFilter.blur(sigmaX: 5, sigmaY: 5, tileMode: TileMode.mirror),
                                                                               child: ContactWidget(
                                                                                   whatsapp: state.user?.phone_number ?? "",
                                                                                   phone: state.user?.phone_number ?? "",
                                                                                   email: state.user?.email ?? ""));
                                                                         },
                                                                       ).whenComplete(() {});
                                                                     },
                                                                     child: Container(
                                                                         width: 95,
                                                                         margin:
                                                                         EdgeInsets.only(left: 3, right: 3),
                                                                         padding:
                                                                         EdgeInsets.only(top: 5, bottom: 5, left: 5, right: 5),
                                                                         decoration:
                                                                         BoxDecoration(
                                                                           color:  AppColors.green,
                                                                           borderRadius:
                                                                           BorderRadius.circular(30),
                                                                         ),
                                                                         child: Center(
                                                                           child: Text(getLang(context, LangKey.contact),
                                                                             style: TextStyle(
                                                                               color: AppColors.lightColor,
                                                                               fontWeight: FontWeight.w400,
                                                                               fontSize: 12,
                                                                             ),
                                                                           ),
                                                                         )
                                                                     ),
                                                                   )
                                                                 ],
                                                               )
                                                           ],
                                                         ),

                                                       ]),
                                                 ),
                                               ),
                                             ],
                                           ),
                                         ],
                                       ),
                                     ),
                                   ),
                                 ],
                               ),),
                             SliverPersistentHeader(
                               pinned: true,
                               delegate: CustomSliverHeaderDelegate(
                                   isAlwaysTransparent: true,
                                   minHeight: 60.0,
                                   maxHeight: 60.0,
                                   child: Container(
                                     width: mdw,
                                     // margin: EdgeInsets.only(top: 14),
                                     padding: EdgeInsets.all(14),
                                     height: 60.0,
                                     decoration: BoxDecoration(
                                       color: Colors.white,
                                       borderRadius: BorderRadius.only(
                                         topLeft: Radius.circular(10),
                                         topRight: Radius.circular(10),
                                       ),
                                       boxShadow: [
                                         BoxShadow(
                                           color: Colors.black.withOpacity(0.1),
                                           blurRadius: 4,
                                           spreadRadius: 0.1,
                                           offset: Offset(0, 1),
                                         ),
                                       ],
                                     ),
                                     child: Center(
                                       child: ListView.separated(
                                         shrinkWrap: true,
                                         itemCount: (currentUser.type == AppLoginType.Business) ? 4 : 3,
                                         scrollDirection: Axis.horizontal,
                                         separatorBuilder: (context, index) {
                                           return SizedBox(
                                             width: 1,
                                           );
                                         },
                                         itemBuilder: (context, index) {
                                           return InkWell(
                                             onTap: () {
                                               setState(() {
                                                 selectedCategory = index;
                                               });
                                               if (selectedCategory == 0) {
                                                 if (currentUser.type == AppLoginType.Business)
                                                 _bloc.add(getReelsByUser(context, state.user!.id!, 1));
                                                 else{
                                                   _bloc.add(getPosts(context, widget.arguments.userId, currentUser.id!, 1));
                                                 }
                                               }
                                             },
                                             child: Container(
                                               height: 30,
                                               width: 65,
                                               child: Column(
                                                 children: [
                                                   Center(
                                                     child: Text(
                                                       currentUser.type == AppLoginType.Business
                                                           ? (index == 0
                                                           ? getLang(context, LangKey.Reels)
                                                           : index == 1
                                                           ? getLang(context, LangKey.Gallery)
                                                           : index == 2
                                                           ? getLang(context, LangKey.Posts)
                                                           : getLang(context, LangKey.About))
                                                           : (index == 0
                                                           ? getLang(context, LangKey.Gallery)
                                                           : index == 1
                                                           ? getLang(context, LangKey.Posts)
                                                           : getLang(context, LangKey.About)),
                                                       style: TextStyle(
                                                         color: index == selectedCategory ? Colors.black : Colors.grey,
                                                         fontSize: 14,
                                                       ),
                                                     ),

                                                   ),
                                                   if (index == selectedCategory)
                                                     Container(
                                                       margin: const EdgeInsets.only(top: 2),
                                                       height: 3,
                                                       width: 35,
                                                       color: Colors.red,
                                                     ),
                                                 ],
                                               ),
                                             ),
                                           );
                                         },
                                       ),
                                     ),
                                   ),
                                   centerWidget: SizedBox(), followWidget: SizedBox()
                               ),
                             ),
                             SliverList(
                               delegate: SliverChildBuilderDelegate(
                                     (BuildContext context, int index) {
                                   return Container(
                                     color: AppColors.whiteColor,
                                     child: Column(
                                       children: [
                                         SizedBox(
                                           height: 14,
                                         ),
                                         // salek delete list
                                         // if (selectedCategory == 0)
                                         //   Visibility(
                                         //     visible: state.Gallery!.length > 0,
                                         //     child: Column(
                                         //       children: [
                                         //         Container(
                                         //           margin:
                                         //           EdgeInsets.symmetric(horizontal: 14),
                                         //           height: 145,
                                         //           decoration: BoxDecoration(
                                         //             color: AppColors.whiteColor,
                                         //             borderRadius: BorderRadius.circular(10),
                                         //             boxShadow: [
                                         //               BoxShadow(
                                         //                 color: AppColors.blackColor
                                         //                     .withOpacity(0.1),
                                         //                 blurRadius: 4,
                                         //                 spreadRadius: 0.1,
                                         //                 offset: Offset(0, 0),
                                         //               )
                                         //             ],
                                         //           ),
                                         //           child: Column(
                                         //             children: [
                                         //               Padding(
                                         //                 padding: const EdgeInsets.symmetric(
                                         //                     horizontal: 14, vertical: 2),
                                         //                 child: Row(
                                         //                   children: [
                                         //                     Text(
                                         //                       getLang(
                                         //                           context, LangKey.Gallery),
                                         //                       style: TextStyle(
                                         //                           fontSize: 16,
                                         //                           fontWeight:
                                         //                           FontWeight.w600),
                                         //                     ),
                                         //                     Spacer(),
                                         //                     TextButton(
                                         //                       onPressed: () {
                                         //                         if (state
                                         //                             .Gallery!.isNotEmpty) {
                                         //                           Navigator.pushNamed(
                                         //                             context,
                                         //                             Routes.imageShow,
                                         //                             arguments:
                                         //                             ImageArguments(
                                         //                                 imageList: state
                                         //                                     .Gallery!,
                                         //                                 selected: 0),
                                         //                           );
                                         //                         }
                                         //                       },
                                         //                       child: Text(
                                         //                         getLang(context,
                                         //                             LangKey.ViewAll),
                                         //                         style: TextStyle(
                                         //                             color: AppColors.font),
                                         //                       ),
                                         //                     ),
                                         //                   ],
                                         //                 ),
                                         //               ),
                                         //               Expanded(
                                         //                 child: ListView.separated(
                                         //                   scrollDirection: Axis.horizontal,
                                         //                   padding: EdgeInsets.only(
                                         //                       left: 14,
                                         //                       right: 14,
                                         //                       bottom: 14),
                                         //                   itemBuilder: (context, index) {
                                         //                     return InkWell(
                                         //                       onTap: () {
                                         //                         Navigator.pushNamed(
                                         //                           context,
                                         //                           Routes.imageShow,
                                         //                           arguments: ImageArguments(
                                         //                               imageList:
                                         //                               state.Gallery!,
                                         //                               selected: index),
                                         //                         );
                                         //                       },
                                         //                       child: Container(
                                         //                           height: 76,
                                         //                           width: 76,
                                         //                           clipBehavior:
                                         //                           Clip.hardEdge,
                                         //                           decoration: BoxDecoration(
                                         //                             borderRadius:
                                         //                             BorderRadius
                                         //                                 .circular(10),
                                         //                           ),
                                         //                           child: state
                                         //                               .Gallery![
                                         //                           index]
                                         //                               .type ==
                                         //                               "VIDEO"
                                         //                               ? VideoShowWidget(
                                         //                             attachment: state
                                         //                                 .Gallery![
                                         //                             index],
                                         //                             isPaused: false,
                                         //                             fromProfile: true,
                                         //                           )
                                         //                               : CachedNetworkImage(
                                         //                             imageUrl: state
                                         //                                 .Gallery![
                                         //                             index]
                                         //                                 .asset!,
                                         //                             fit: BoxFit.cover,
                                         //                           )),
                                         //                     );
                                         //                   },
                                         //                   separatorBuilder:
                                         //                       (context, index) {
                                         //                     return SizedBox(
                                         //                       width: 7,
                                         //                     );
                                         //                   },
                                         //                   itemCount: state.Gallery!.length,
                                         //                 ),
                                         //               )
                                         //             ],
                                         //           ),
                                         //         ),
                                         //         SizedBox(
                                         //           height: 14,
                                         //         ),
                                         //       ],
                                         //     ),
                                         //   ),

                                         if((currentUser.type == AppLoginType.Business))...[
                                         if (selectedCategory == 0)
                                           BlocBuilder<ProfileBloc, ProfileState>(
                                             builder: (context, state) {
                                               if (state.ReelState == StateEnum.loading) {
                                                 return Center(
                                                   child: CircularProgressIndicator(
                                                     color: AppColors.font,
                                                   ),
                                                 );
                                               } else if (state.Reels.length == 0)
                                                 return Visibility(
                                                   visible: state.Reels.length == 0,
                                                   child: Column(
                                                     mainAxisAlignment:
                                                     MainAxisAlignment.center,
                                                     crossAxisAlignment:
                                                     CrossAxisAlignment.center,
                                                     children: [
                                                       Center(
                                                         child: SizedBox(
                                                             width: 180,
                                                             child: Image.asset(
                                                                 Assets.newsFeedIsEmpty)),
                                                       ),
                                                       Text(
                                                         getLang(context, LangKey.NoReels),
                                                         style: TextStyle(
                                                             fontSize: 20,
                                                             fontWeight: FontWeight.w600),
                                                       ),
                                                     ],
                                                   ),
                                                 );
                                               else
                                                 return Column(
                                                   children: [
                                                     NotificationListener(
                                                       onNotification: (notification) {
                                                         if (notification
                                                         is ScrollStartNotification) {
                                                           if (state.ReelsPagination !=
                                                               null &&
                                                               state.ReelsPagination!
                                                                   .next_page !=
                                                                   null) {
                                                             final maxScroll =
                                                                 MainScrollReels.position
                                                                     .maxScrollExtent;
                                                             final currentScroll =
                                                                 MainScrollReels.offset;
                                                             if (currentScroll >=
                                                                 maxScroll -
                                                                     (maxScroll / 20)) {
                                                               if (currentUser.type != AppLoginType.Business)
                                                               _bloc.add(getReelsByUser(
                                                                   context,
                                                                   widget.arguments.userId,
                                                                   state.ReelsPagination!
                                                                       .next_page ??
                                                                       0));
                                                             }
                                                           }
                                                         }
                                                         return true;
                                                       },
                                                       child: GridView.builder(
                                                         controller: MainScrollReels,
                                                         padding: EdgeInsets.symmetric(
                                                             horizontal: 14),
                                                         itemCount: state.Reels.length,
                                                         shrinkWrap: true,
                                                         physics: BouncingScrollPhysics(),
                                                         itemBuilder: (context, index) {
                                                           return Container(
                                                               height: 290,
                                                               clipBehavior: Clip.hardEdge,
                                                               decoration: BoxDecoration(
                                                                 borderRadius:
                                                                 BorderRadius.circular(
                                                                     10),
                                                               ),
                                                               child: InkWell(
                                                                 onTap: () {
                                                                   Navigator.pushNamed(
                                                                       context,
                                                                       Routes.reelDetails,
                                                                       arguments:
                                                                       ReelsArguments(
                                                                           Reels: state
                                                                               .Reels,
                                                                           index:
                                                                           index, isFromProfile:  true));
                                                                 },
                                                                 child: CustomReel(
                                                                   isGridView : true,
                                                                   reel: state.Reels[index],
                                                                   playDuration: Duration(seconds: 5),
                                                                 ),
                                                               ));
                                                         },
                                                         gridDelegate:
                                                         SliverGridDelegateWithFixedCrossAxisCount(
                                                           mainAxisSpacing: 7,
                                                           crossAxisCount: 2,
                                                           crossAxisSpacing: 7,
                                                           childAspectRatio: 0.75,
                                                         ),
                                                       ),
                                                     ),
                                                     SizedBox(
                                                       height: 14,
                                                     ),
                                                     if (state.NewReelState ==
                                                         StateEnum.loading)
                                                       Center(
                                                         child: CircularProgressIndicator(
                                                           color: AppColors.font,
                                                         ),
                                                       ),
                                                     if (state.NewReelState !=
                                                         StateEnum.loading &&
                                                         (state.ReelsPagination != null &&
                                                             state.ReelsPagination!
                                                                 .next_page !=
                                                                 null))
                                                       Center(
                                                         child: InkWell(
                                                           onTap: () {
                                                             state.ReelState =
                                                                 StateEnum.start;
                                                             if (currentUser.type != AppLoginType.Business)
                                                             _bloc.add(getReelsByUser(
                                                                 context,
                                                                 widget.arguments.userId,
                                                                 state.ReelsPagination!
                                                                     .next_page ??
                                                                     0));
                                                           },
                                                           child: Container(
                                                             padding: EdgeInsets.symmetric(
                                                                 horizontal: 20,
                                                                 vertical: 7),
                                                             height: 35,
                                                             decoration: BoxDecoration(
                                                               boxShadow: [
                                                                 BoxShadow(
                                                                   color: AppColors
                                                                       .blackColor
                                                                       .withOpacity(0.15),
                                                                   blurRadius: 2,
                                                                   spreadRadius: 1,
                                                                   offset: Offset(0, 2),
                                                                 )
                                                               ],
                                                               color: AppColors.whiteColor,
                                                               borderRadius:
                                                               BorderRadius.circular(20),
                                                             ),
                                                             child: Text(
                                                               "Load More",
                                                               style: TextStyle(
                                                                 color: AppColors.Grey,
                                                                 fontSize: 13,
                                                                 fontWeight: FontWeight.w400,
                                                               ),
                                                             ),
                                                           ),
                                                         ),
                                                       )
                                                   ],
                                                 );
                                             },
                                           ),

                                         if (selectedCategory == 2)
                                           Visibility(
                                             visible: state.Posts.length == 0,
                                             child: Column(
                                               mainAxisAlignment: MainAxisAlignment.center,
                                               crossAxisAlignment: CrossAxisAlignment.center,
                                               children: [
                                                 Center(
                                                   child: SizedBox(
                                                       width: 180,
                                                       child: Image.asset(
                                                           Assets.newsFeedIsEmpty)),
                                                 ),
                                                 Text(
                                                   getLang(context, LangKey.NoPosts),
                                                   style: TextStyle(
                                                       fontSize: 20,
                                                       fontWeight: FontWeight.w600),
                                                 ),
                                               ],
                                             ),
                                           ),
                                         if (selectedCategory == 2)
                                           NotificationListener(
                                             onNotification: (notification) {
                                               if (notification
                                               is ScrollStartNotification) {
                                                 if (state.PostsPagination != null &&
                                                     state.PostsPagination!.next_page !=
                                                         null) {
                                                   final maxScroll = MainScrollPosts
                                                       .position.maxScrollExtent;
                                                   final currentScroll =
                                                       MainScrollPosts.offset;
                                                   if (currentScroll >=
                                                       maxScroll - (maxScroll / 20)) {
                                                     state.LoadingPosts = StateEnum.start;
                                                     _bloc.add(getPosts(
                                                         context,
                                                         widget.arguments.userId,
                                                         currentUser.id!,
                                                         state.PostsPagination!
                                                             .next_page ??
                                                             0));
                                                   }
                                                 }
                                               }
                                               return true;
                                             },
                                             child: BlocBuilder<ProfileBloc, ProfileState>(
                                               builder: (context, state) {
                                                 return Column(
                                                   children: [
                                                     ListView.separated(
                                                         controller: MainScrollPosts,
                                                         physics: PageScrollPhysics(),
                                                         shrinkWrap: true,
                                                         itemCount: state.Posts.length,
                                                         separatorBuilder:
                                                             (context, index) {
                                                           return SizedBox(
                                                             height: 14,
                                                           );
                                                         },
                                                         itemBuilder: (context, index) {
                                                           return CustomPost(
                                                             mdw: mdw,
                                                             FromProfile: true,
                                                             postContent:
                                                             state.Posts[index],
                                                             imageCount: 1,
                                                             MyProfile: currentUser.id ==
                                                                 state.user!.id,
                                                             sharePost: () async {
                                                               await Shares().share(state
                                                                   .Posts[index]
                                                                   .share_url!);
                                                             },
                                                             OptionsPublic: () async {
                                                               bool followDetect = state
                                                                   .Posts[index]
                                                                   .user!
                                                                   .following!;
                                                               await optionsPuplic(
                                                                   context,
                                                                   currentUser,
                                                                   state.Posts[index],
                                                                   MediaTypes.post,false);
                                                               if (followDetect !=
                                                                   state.Posts[index].user!
                                                                       .following!) {
                                                                 _bloc.add(EmitList(
                                                                     state.Posts[0].user!
                                                                         .id,
                                                                     state.Posts[0].user!
                                                                         .following,
                                                                     currentUser.id!));
                                                               }
                                                             },
                                                             likesList: () {
                                                               if (state.Posts[index]
                                                                   .likes_count! >
                                                                   0) {
                                                                 InteractiveList(
                                                                     context,
                                                                     currentUser,
                                                                     state.Posts[index],
                                                                     MediaTypes.post,
                                                                     false);
                                                               }
                                                             },
                                                             currentUser: currentUser,
                                                             deletePost: () {
                                                               showDialog(
                                                                 context: context,
                                                                 builder: (context1) {
                                                                   return CustomDialogBox(
                                                                     check: false,
                                                                     title: getLang(
                                                                         context1,
                                                                         LangKey
                                                                             .areYouSureToDelete),
                                                                     textInButton: getLang(
                                                                         context1,
                                                                         LangKey.yes),
                                                                     textInButton2:
                                                                     getLang(context1,
                                                                         LangKey.no),
                                                                     callback: () {
                                                                       Navigator.of(
                                                                           context1)
                                                                           .pop();
                                                                       Navigator.of(
                                                                           context)
                                                                           .pop();
                                                                       BlocProvider.of<
                                                                           ProfileBloc>(
                                                                           context)
                                                                           .add(removePost(
                                                                           context,
                                                                           state
                                                                               .Posts[
                                                                           index]
                                                                               .id!));
                                                                     },
                                                                     callback2: () {
                                                                       Navigator.pop(
                                                                           context1);
                                                                     },
                                                                     icon: Icons.info,
                                                                   );
                                                                 },
                                                               );
                                                             },
                                                             likePost: () {
                                                               if (state
                                                                   .Posts[index].liked!) {
                                                                 //unlike
                                                                 BlocProvider.of<
                                                                     ProfileBloc>(
                                                                     context)
                                                                     .add(unLikePost(
                                                                     context,
                                                                     state.Posts[index]
                                                                         .id!));
                                                               } else {
                                                                 //like
                                                                 BlocProvider.of<
                                                                     ProfileBloc>(
                                                                     context)
                                                                     .add(likePost(
                                                                     context,
                                                                     state.Posts[index]
                                                                         .id!));
                                                               }
                                                             },
                                                             editPost: () {
                                                               Navigator.of(context).pop();
                                                               UpdatePost(
                                                                   context,
                                                                   state.Posts[index],
                                                                   state);
                                                             },
                                                             pinnPost: () {
                                                               Navigator.pop(context);
                                                               bool pinn = false;
                                                               if (LocalStorageService()
                                                                   .pinned ==
                                                                   null ||
                                                                   LocalStorageService()
                                                                       .pinned !=
                                                                       state.Posts[index]
                                                                           .id)
                                                                 pinn = true;
                                                               BlocProvider.of<
                                                                   ProfileBloc>(
                                                                   context)
                                                                   .add(pinnPost(
                                                                   context,
                                                                   state.Posts[index]
                                                                       .id!,
                                                                   pinn));
                                                             },
                                                           );
                                                         }),
                                                     SizedBox(
                                                       height: 14,
                                                     ),
                                                     if (state.NewPostState ==
                                                         StateEnum.loading)
                                                       Center(
                                                         child: CircularProgressIndicator(
                                                           color: AppColors.font,
                                                         ),
                                                       ),
                                                     if (state.NewPostState !=
                                                         StateEnum.loading &&
                                                         (state.PostsPagination != null &&
                                                             state.PostsPagination!
                                                                 .next_page !=
                                                                 null))
                                                       Center(
                                                         child: InkWell(
                                                           onTap: () {
                                                             state.LoadingPosts =
                                                                 StateEnum.start;

                                                             _bloc.add(getPosts(
                                                                 context,
                                                                 widget.arguments.userId,
                                                                 currentUser.id!,
                                                                 state.PostsPagination!
                                                                     .next_page ??
                                                                     0));
                                                           },
                                                           child: Container(
                                                             padding: EdgeInsets.symmetric(
                                                                 horizontal: 20,
                                                                 vertical: 7),
                                                             height: 35,
                                                             decoration: BoxDecoration(
                                                               boxShadow: [
                                                                 BoxShadow(
                                                                   color: AppColors
                                                                       .blackColor
                                                                       .withOpacity(0.15),
                                                                   blurRadius: 2,
                                                                   spreadRadius: 1,
                                                                   offset: Offset(0, 2),
                                                                 )
                                                               ],
                                                               color: AppColors.whiteColor,
                                                               borderRadius:
                                                               BorderRadius.circular(
                                                                   20),
                                                             ),
                                                             child: Text(
                                                               "Load More",
                                                               style: TextStyle(
                                                                 color: AppColors.Grey,
                                                                 fontSize: 13,
                                                                 fontWeight:
                                                                 FontWeight.w400,
                                                               ),
                                                             ),
                                                           ),
                                                         ),
                                                       )
                                                   ],
                                                 );
                                               },
                                             ),
                                           ),
                                         if (selectedCategory == 1)
                                           Visibility(
                                             visible: state.Gallery!.length == 0,
                                             child: Column(
                                               mainAxisAlignment: MainAxisAlignment.center,
                                               crossAxisAlignment: CrossAxisAlignment.center,
                                               children: [
                                                 Center(
                                                   child: SizedBox(
                                                       width: 180,
                                                       child: Image.asset(
                                                           Assets.newsFeedIsEmpty)),
                                                 ),
                                                 Text(
                                                   getLang(context, LangKey.noImages),
                                                   style: TextStyle(
                                                       fontSize: 20,
                                                       fontWeight: FontWeight.w600),
                                                 ),
                                               ],
                                             ),
                                           ),
                                         if (selectedCategory == 1)
                                           Column(
                                             children: [
                                               NotificationListener(
                                                 onNotification: (notification) {
                                                   if (notification
                                                   is ScrollStartNotification) {
                                                     if (state.GalleryPagination != null &&
                                                         state.GalleryPagination!
                                                             .next_page !=
                                                             null) {
                                                       final maxScroll = MainScrollGallery
                                                           .position.maxScrollExtent;
                                                       final currentScroll =
                                                           MainScrollGallery.offset;
                                                       if (currentScroll >=
                                                           maxScroll - (maxScroll / 20)) {
                                                         state.LoadingGallery =
                                                             StateEnum.start;
                                                         _bloc.add(getGallery(
                                                             context,
                                                             widget.arguments.userId,
                                                             state.GalleryPagination!
                                                                 .next_page ??
                                                                 0));
                                                       }
                                                     }
                                                   }
                                                   return true;
                                                 },
                                                 child: GridView.builder(
                                                   controller: MainScrollGallery,
                                                   padding:
                                                   EdgeInsets.symmetric(horizontal: 14),
                                                   itemCount: state.Gallery!.length,
                                                   shrinkWrap: true,
                                                   physics: BouncingScrollPhysics(),
                                                   itemBuilder: (context, index) {
                                                     return InkWell(
                                                       onTap: () {
                                                         Navigator.pushNamed(
                                                           context,
                                                           Routes.imageShow,
                                                           arguments: ImageArguments(
                                                               imageList: state.Gallery!,
                                                               selected: index),
                                                         );
                                                       },
                                                       child: Container(
                                                           height: 180,
                                                           clipBehavior: Clip.hardEdge,
                                                           decoration: BoxDecoration(
                                                             borderRadius:
                                                             BorderRadius.circular(10),
                                                           ),
                                                           child: state.Gallery![index].type == "VIDEO" ? VideoShowWidget(
                                                             attachment: state.Gallery![index],
                                                             isPaused: true,
                                                           ) : CachedNetworkImage(
                                                             imageUrl: state
                                                                 .Gallery![index].asset!,
                                                             fit: BoxFit.cover,
                                                           )
                                                       ),
                                                     );
                                                   },
                                                   gridDelegate:
                                                   SliverGridDelegateWithFixedCrossAxisCount(
                                                     mainAxisSpacing: 5,
                                                     crossAxisCount: 3,
                                                     crossAxisSpacing: 5,
                                                     childAspectRatio: 1,
                                                   ),
                                                 ),
                                               ),
                                               SizedBox(
                                                 height: 14,
                                               ),
                                               if (state.NewGalleryState ==
                                                   StateEnum.loading)
                                                 Center(
                                                   child: CircularProgressIndicator(
                                                     color: AppColors.font,
                                                   ),
                                                 ),
                                               if (state.NewGalleryState !=
                                                   StateEnum.loading &&
                                                   (state.GalleryPagination != null &&
                                                       state.GalleryPagination!.next_page !=
                                                           null))
                                                 Center(
                                                   child: InkWell(
                                                     onTap: () {
                                                       state.LoadingGallery =
                                                           StateEnum.start;

                                                       _bloc.add(getGallery(
                                                           context,
                                                           widget.arguments.userId,
                                                           state.GalleryPagination!
                                                               .next_page ??
                                                               0));
                                                     },
                                                     child: Container(
                                                       padding: EdgeInsets.symmetric(
                                                           horizontal: 20, vertical: 7),
                                                       height: 35,
                                                       decoration: BoxDecoration(
                                                         boxShadow: [
                                                           BoxShadow(
                                                             color: AppColors.blackColor
                                                                 .withOpacity(0.15),
                                                             blurRadius: 2,
                                                             spreadRadius: 1,
                                                             offset: Offset(0, 2),
                                                           )
                                                         ],
                                                         color: AppColors.whiteColor,
                                                         borderRadius:
                                                         BorderRadius.circular(20),
                                                       ),
                                                       child: Text(
                                                         "Load More",
                                                         style: TextStyle(
                                                           color: AppColors.Grey,
                                                           fontSize: 13,
                                                           fontWeight: FontWeight.w400,
                                                         ),
                                                       ),
                                                     ),
                                                   ),
                                                 )
                                             ],
                                           ),

                                         if (selectedCategory == 3)
                                           Column(
                                             children: [
                                               if (state.user!.type ==
                                                   AppLoginType.Business &&
                                                   !isEmptyWorkingList(state.user!))
                                                 Column(
                                                   children: [
                                                     Container(
                                                       clipBehavior: Clip.hardEdge,
                                                       margin: EdgeInsets.symmetric(
                                                           horizontal: 14),
                                                       padding: EdgeInsets.all(14),
                                                       decoration: BoxDecoration(
                                                           borderRadius:
                                                           BorderRadius.circular(10),
                                                           color: AppColors.whiteColor),
                                                       child: Column(
                                                         children: [
                                                           Row(
                                                             children: [
                                                               Text(
                                                                 getLang(context,
                                                                     LangKey.WorkingHours),
                                                                 style: TextStyle(
                                                                     fontSize: 12,
                                                                     fontWeight:
                                                                     FontWeight.w600),
                                                               ),
                                                             ],
                                                           ),
                                                           SizedBox(
                                                             height: 14,
                                                           ),
                                                           ListView.separated(
                                                               physics:
                                                               NeverScrollableScrollPhysics(),
                                                               shrinkWrap: true,
                                                               itemBuilder:
                                                                   (context, index) {
                                                                 return Row(
                                                                   children: [
                                                                     Container(
                                                                       width: 35,
                                                                       child: Text(
                                                                         workingList[index]
                                                                         ['name'],
                                                                         style: TextStyle(
                                                                             fontSize: 12),
                                                                       ),
                                                                     ),
                                                                     SizedBox(
                                                                       width: 14,
                                                                     ),
                                                                     Expanded(
                                                                         child:
                                                                         MySeparator()),
                                                                     SizedBox(
                                                                       width: 14,
                                                                     ),
                                                                     Container(
                                                                       width: 80,
                                                                       child: Text(
                                                                         workingList[index]
                                                                         ['value'],
                                                                         style: TextStyle(
                                                                             fontSize: 12),
                                                                       ),
                                                                     ),
                                                                   ],
                                                                 );
                                                               },
                                                               separatorBuilder:
                                                                   (context, index) {
                                                                 return SizedBox(height: 14);
                                                               },
                                                               itemCount:
                                                               workingList.length),
                                                         ],
                                                       ),
                                                     ),

                                                     SizedBox(
                                                       height: 14,
                                                     ),
                                                   ],
                                                 ),


                                               // salek about items started

                                               AboutUserItem(title: getTrans(LangKey.BusinessName) , value: state.user!.name ?? "", isLocation: false),
                                               AboutUserItem(title: getTrans(LangKey.Category) , value: state.user!.category?.title ?? "", isLocation: false),
                                               AboutUserItem(title: getTrans(LangKey.Email) , value: state.user!.email ?? "", isLocation: false),
                                               AboutUserItem(title: getTrans(LangKey.MobileNumber) , value: state.user!.phone_number ?? "", isLocation: false),
                                               AboutUserItem(title: getTrans(LangKey.Bio) , value: state.user!.bio ?? "", isLocation: false),
                                               AboutUserItem(title: "${getTrans(LangKey.Country)} ${getTrans(LangKey.City)}", value: "${state.user!.country?.name_en}_${state.user!.city?.name_en}", isLocation: false),

                                               if( state.user!.lat != null || state.user!.lng != null)
                                               AboutUserItem(
                                                     title: getTrans(LangKey.Location),
                                                     value: state.user!.address ?? "",
                                                     isLocation: true,
                                                     userName: state.user!.name!,
                                                     fullAddress: state.user!.address!,
                                                     lat: state.user!.lat!,
                                                     lng: state.user!.lng!
                                               ),

                                                 // salek about items end

                                               Container(
                                                 clipBehavior: Clip.hardEdge,
                                                 margin:
                                                 EdgeInsets.symmetric(horizontal: 14),
                                                 decoration: BoxDecoration(
                                                     borderRadius: BorderRadius.circular(10),
                                                     color: AppColors.whiteColor),
                                                 child: ListView.separated(
                                                   physics: BouncingScrollPhysics(),
                                                   padding: EdgeInsets.all(14),
                                                   shrinkWrap: true,
                                                   itemCount: aboutList.length + 1,
                                                   itemBuilder: (context, index) {
                                                     if (index == aboutList.length) {
                                                       return Row(
                                                         children: [
                                                           Visibility(
                                                             visible: state.user!.links!
                                                                 .where((el) =>
                                                             el.type! ==
                                                                 LinksTypes.facebook)
                                                                 .length >
                                                                 0,
                                                             child: Expanded(
                                                               child: InkWell(
                                                                 onTap: () async {
                                                                   final _url = Uri.parse(state
                                                                       .user!.links!
                                                                       .firstWhere((el) =>
                                                                   el.type ==
                                                                       LinksTypes
                                                                           .facebook)
                                                                       .link ??
                                                                       "");
                                                                   if (!await launchUrl(_url,
                                                                       mode: LaunchMode
                                                                           .externalApplication)) {
                                                                     // <--
                                                                     throw Exception(
                                                                         'Could not launch $_url');
                                                                   }
                                                                 },
                                                                 child: Container(
                                                                   height: 45,
                                                                   decoration: BoxDecoration(
                                                                     color: AppColors
                                                                         .whiteColor,
                                                                     borderRadius:
                                                                     BorderRadius
                                                                         .circular(5),
                                                                     border: Border.all(
                                                                         color: AppColors
                                                                             .lightGrey
                                                                             .withOpacity(
                                                                             0.5),
                                                                         width: 1),
                                                                   ),
                                                                   child: Row(
                                                                     mainAxisAlignment:
                                                                     MainAxisAlignment
                                                                         .spaceEvenly,
                                                                     children: [
                                                                       Container(
                                                                         height: 24,
                                                                         width: 24,
                                                                         child: Image.asset(
                                                                           Assets.facebook,
                                                                           fit: BoxFit.cover,
                                                                         ),
                                                                       ),
                                                                       Text(
                                                                         getLang(
                                                                             context,
                                                                             LangKey
                                                                                 .Facebook),
                                                                         style: TextStyle(
                                                                             fontSize: 12,
                                                                             color: AppColors
                                                                                 .Grey),
                                                                       )
                                                                     ],
                                                                   ),
                                                                 ),
                                                               ),
                                                             ),
                                                           ),
                                                           Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes
                                                                       .facebook)
                                                                   .length ==
                                                                   0,
                                                               child: Spacer()),
                                                           Visibility(
                                                             visible: state.user!.links!
                                                                 .where((el) =>
                                                             el.type! ==
                                                                 LinksTypes.facebook)
                                                                 .length >
                                                                 0,
                                                             child: SizedBox(
                                                               width: 14,
                                                             ),
                                                           ),
                                                           Visibility(
                                                             visible: state.user!.links!
                                                                 .where((el) =>
                                                             el.type! ==
                                                                 LinksTypes.youtube)
                                                                 .length >
                                                                 0,
                                                             child: Expanded(
                                                               child: InkWell(
                                                                 onTap: () async {
                                                                   final _url = Uri.parse(state
                                                                       .user!.links!
                                                                       .firstWhere((el) =>
                                                                   el.type ==
                                                                       LinksTypes
                                                                           .youtube)
                                                                       .link ??
                                                                       "");
                                                                   if (!await launchUrl(_url,
                                                                       mode: LaunchMode
                                                                           .externalApplication)) {
                                                                     // <--
                                                                     throw Exception(
                                                                         'Could not launch $_url');
                                                                   }
                                                                 },
                                                                 child: Container(
                                                                   height: 45,
                                                                   decoration: BoxDecoration(
                                                                     color: AppColors
                                                                         .whiteColor,
                                                                     borderRadius:
                                                                     BorderRadius
                                                                         .circular(5),
                                                                     border: Border.all(
                                                                         color: AppColors
                                                                             .lightGrey
                                                                             .withOpacity(
                                                                             0.5),
                                                                         width: 1),
                                                                   ),
                                                                   child: Row(
                                                                     mainAxisAlignment:
                                                                     MainAxisAlignment
                                                                         .spaceEvenly,
                                                                     children: [
                                                                       Container(
                                                                         height: 24,
                                                                         width: 24,
                                                                         child: Image.asset(
                                                                           Assets.youtube,
                                                                           fit: BoxFit.cover,
                                                                         ),
                                                                       ),
                                                                       Text(
                                                                         getLang(
                                                                             context,
                                                                             LangKey
                                                                                 .Youtube),
                                                                         style: TextStyle(
                                                                             fontSize: 12,
                                                                             color: AppColors
                                                                                 .Grey),
                                                                       )
                                                                     ],
                                                                   ),
                                                                 ),
                                                               ),
                                                             ),
                                                           ),
                                                           SizedBox(
                                                             width: 14,
                                                           ),
                                                           Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes
                                                                       .youtube)
                                                                   .length ==
                                                                   0,
                                                               child: Spacer()),
                                                           Visibility(
                                                             visible: state.user!.links!
                                                                 .where((el) =>
                                                             el.type! ==
                                                                 LinksTypes
                                                                     .instagram)
                                                                 .length >
                                                                 0,
                                                             child: Expanded(
                                                               child: InkWell(
                                                                 onTap: () async {
                                                                   final _url = Uri.parse(state
                                                                       .user!.links!
                                                                       .firstWhere((el) =>
                                                                   el.type ==
                                                                       LinksTypes
                                                                           .instagram)
                                                                       .link ??
                                                                       "");
                                                                   if (!await launchUrl(_url,
                                                                       mode: LaunchMode
                                                                           .externalApplication)) {
                                                                     // <--
                                                                     throw Exception(
                                                                         'Could not launch $_url');
                                                                   }
                                                                 },
                                                                 child: Container(
                                                                   height: 45,
                                                                   decoration: BoxDecoration(
                                                                     color: AppColors
                                                                         .whiteColor,
                                                                     borderRadius:
                                                                     BorderRadius
                                                                         .circular(5),
                                                                     border: Border.all(
                                                                         color: AppColors
                                                                             .lightGrey
                                                                             .withOpacity(
                                                                             0.5),
                                                                         width: 1),
                                                                   ),
                                                                   child: Row(
                                                                     mainAxisAlignment:
                                                                     MainAxisAlignment
                                                                         .spaceEvenly,
                                                                     children: [
                                                                       Container(
                                                                         height: 24,
                                                                         width: 24,
                                                                         child: Image.asset(
                                                                           Assets.instagram,
                                                                           fit: BoxFit.cover,
                                                                         ),
                                                                       ),
                                                                       Text(
                                                                         getLang(
                                                                             context,
                                                                             LangKey
                                                                                 .Instagram),
                                                                         style: TextStyle(
                                                                             fontSize: 12,
                                                                             color: AppColors
                                                                                 .Grey),
                                                                       )
                                                                     ],
                                                                   ),
                                                                 ),
                                                               ),
                                                             ),
                                                           ),
                                                           Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes
                                                                       .instagram)
                                                                   .length ==
                                                                   0,
                                                               child: Spacer()),
                                                         ],
                                                       );
                                                     } else {
                                                       return Column(
                                                         crossAxisAlignment:
                                                         CrossAxisAlignment.start,
                                                         children: [
                                                           Text(
                                                             aboutList[index]['name'],
                                                             style: TextStyle(
                                                                 fontSize: 10,
                                                                 color: AppColors.Grey),
                                                           ),
                                                           Text(
                                                             aboutList[index]['value'],
                                                             style: TextStyle(
                                                                 fontSize: 12,
                                                                 fontWeight:
                                                                 FontWeight.w600),
                                                           )
                                                         ],
                                                       );
                                                     }
                                                   },
                                                   separatorBuilder: (context, index) {
                                                     return Divider();
                                                   },
                                                 ),
                                               ),
                                             ],
                                           ),
                                         ],

                                         if((currentUser.type != AppLoginType.Business))...[

                                           if (selectedCategory == 1)
                                             Visibility(
                                               visible: state.Posts.length == 0,
                                               child: Column(
                                                 mainAxisAlignment: MainAxisAlignment.center,
                                                 crossAxisAlignment: CrossAxisAlignment.center,
                                                 children: [
                                                   Center(
                                                     child: SizedBox(
                                                         width: 180,
                                                         child: Image.asset(
                                                             Assets.newsFeedIsEmpty)),
                                                   ),
                                                   Text(
                                                     getLang(context, LangKey.NoPosts),
                                                     style: TextStyle(
                                                         fontSize: 20,
                                                         fontWeight: FontWeight.w600),
                                                   ),
                                                 ],
                                               ),
                                             ),
                                           if (selectedCategory == 1)
                                             NotificationListener(
                                               onNotification: (notification) {
                                                 if (notification
                                                 is ScrollStartNotification) {
                                                   if (state.PostsPagination != null &&
                                                       state.PostsPagination!.next_page !=
                                                           null) {
                                                     final maxScroll = MainScrollPosts
                                                         .position.maxScrollExtent;
                                                     final currentScroll =
                                                         MainScrollPosts.offset;
                                                     if (currentScroll >=
                                                         maxScroll - (maxScroll / 20)) {
                                                       state.LoadingPosts = StateEnum.start;
                                                       _bloc.add(getPosts(
                                                           context,
                                                           widget.arguments.userId,
                                                           currentUser.id!,
                                                           state.PostsPagination!
                                                               .next_page ??
                                                               0));
                                                     }
                                                   }
                                                 }
                                                 return true;
                                               },
                                               child: BlocBuilder<ProfileBloc, ProfileState>(
                                                 builder: (context, state) {
                                                   return Column(
                                                     children: [
                                                       ListView.separated(
                                                           controller: MainScrollPosts,
                                                           physics: PageScrollPhysics(),
                                                           shrinkWrap: true,
                                                           itemCount: state.Posts.length,
                                                           separatorBuilder:
                                                               (context, index) {
                                                             return SizedBox(
                                                               height: 14,
                                                             );
                                                           },
                                                           itemBuilder: (context, index) {
                                                             return CustomPost(
                                                               mdw: mdw,
                                                               FromProfile: true,
                                                               postContent:
                                                               state.Posts[index],
                                                               imageCount: 1,
                                                               MyProfile: currentUser.id ==
                                                                   state.user!.id,
                                                               sharePost: () async {
                                                                 await Shares().share(state
                                                                     .Posts[index]
                                                                     .share_url!);
                                                               },
                                                               OptionsPublic: () async {
                                                                 bool followDetect = state
                                                                     .Posts[index]
                                                                     .user!
                                                                     .following!;
                                                                 await optionsPuplic(
                                                                     context,
                                                                     currentUser,
                                                                     state.Posts[index],
                                                                     MediaTypes.post,false);
                                                                 if (followDetect !=
                                                                     state.Posts[index].user!
                                                                         .following!) {
                                                                   _bloc.add(EmitList(
                                                                       state.Posts[0].user!
                                                                           .id,
                                                                       state.Posts[0].user!
                                                                           .following,
                                                                       currentUser.id!));
                                                                 }
                                                               },
                                                               likesList: () {
                                                                 if (state.Posts[index]
                                                                     .likes_count! >
                                                                     0) {
                                                                   InteractiveList(
                                                                       context,
                                                                       currentUser,
                                                                       state.Posts[index],
                                                                       MediaTypes.post,
                                                                       false);
                                                                 }
                                                               },
                                                               currentUser: currentUser,
                                                               deletePost: () {
                                                                 showDialog(
                                                                   context: context,
                                                                   builder: (context1) {
                                                                     return CustomDialogBox(
                                                                       check: false,
                                                                       title: getLang(
                                                                           context1,
                                                                           LangKey
                                                                               .areYouSureToDelete),
                                                                       textInButton: getLang(
                                                                           context1,
                                                                           LangKey.yes),
                                                                       textInButton2:
                                                                       getLang(context1,
                                                                           LangKey.no),
                                                                       callback: () {
                                                                         Navigator.of(
                                                                             context1)
                                                                             .pop();
                                                                         Navigator.of(
                                                                             context)
                                                                             .pop();
                                                                         BlocProvider.of<
                                                                             ProfileBloc>(
                                                                             context)
                                                                             .add(removePost(
                                                                             context,
                                                                             state
                                                                                 .Posts[
                                                                             index]
                                                                                 .id!));
                                                                       },
                                                                       callback2: () {
                                                                         Navigator.pop(
                                                                             context1);
                                                                       },
                                                                       icon: Icons.info,
                                                                     );
                                                                   },
                                                                 );
                                                               },
                                                               likePost: () {
                                                                 if (state
                                                                     .Posts[index].liked!) {
                                                                   //unlike
                                                                   BlocProvider.of<
                                                                       ProfileBloc>(
                                                                       context)
                                                                       .add(unLikePost(
                                                                       context,
                                                                       state.Posts[index]
                                                                           .id!));
                                                                 } else {
                                                                   //like
                                                                   BlocProvider.of<
                                                                       ProfileBloc>(
                                                                       context)
                                                                       .add(likePost(
                                                                       context,
                                                                       state.Posts[index]
                                                                           .id!));
                                                                 }
                                                               },
                                                               editPost: () {
                                                                 Navigator.of(context).pop();
                                                                 UpdatePost(
                                                                     context,
                                                                     state.Posts[index],
                                                                     state);
                                                               },
                                                               pinnPost: () {
                                                                 Navigator.pop(context);
                                                                 bool pinn = false;
                                                                 if (LocalStorageService()
                                                                     .pinned ==
                                                                     null ||
                                                                     LocalStorageService()
                                                                         .pinned !=
                                                                         state.Posts[index]
                                                                             .id)
                                                                   pinn = true;
                                                                 BlocProvider.of<
                                                                     ProfileBloc>(
                                                                     context)
                                                                     .add(pinnPost(
                                                                     context,
                                                                     state.Posts[index]
                                                                         .id!,
                                                                     pinn));
                                                               },
                                                             );
                                                           }),
                                                       SizedBox(
                                                         height: 14,
                                                       ),
                                                       if (state.NewPostState ==
                                                           StateEnum.loading)
                                                         Center(
                                                           child: CircularProgressIndicator(
                                                             color: AppColors.font,
                                                           ),
                                                         ),
                                                       if (state.NewPostState !=
                                                           StateEnum.loading &&
                                                           (state.PostsPagination != null &&
                                                               state.PostsPagination!
                                                                   .next_page !=
                                                                   null))
                                                         Center(
                                                           child: InkWell(
                                                             onTap: () {
                                                               state.LoadingPosts =
                                                                   StateEnum.start;

                                                               _bloc.add(getPosts(
                                                                   context,
                                                                   widget.arguments.userId,
                                                                   currentUser.id!,
                                                                   state.PostsPagination!
                                                                       .next_page ??
                                                                       0));
                                                             },
                                                             child: Container(
                                                               padding: EdgeInsets.symmetric(
                                                                   horizontal: 20,
                                                                   vertical: 7),
                                                               height: 35,
                                                               decoration: BoxDecoration(
                                                                 boxShadow: [
                                                                   BoxShadow(
                                                                     color: AppColors
                                                                         .blackColor
                                                                         .withOpacity(0.15),
                                                                     blurRadius: 2,
                                                                     spreadRadius: 1,
                                                                     offset: Offset(0, 2),
                                                                   )
                                                                 ],
                                                                 color: AppColors.whiteColor,
                                                                 borderRadius:
                                                                 BorderRadius.circular(
                                                                     20),
                                                               ),
                                                               child: Text(
                                                                 "Load More",
                                                                 style: TextStyle(
                                                                   color: AppColors.Grey,
                                                                   fontSize: 13,
                                                                   fontWeight:
                                                                   FontWeight.w400,
                                                                 ),
                                                               ),
                                                             ),
                                                           ),
                                                         )
                                                     ],
                                                   );
                                                 },
                                               ),
                                             ),


                                           if (selectedCategory == 0)
                                             Visibility(
                                               visible: state.Gallery!.length == 0,
                                               child: Column(
                                                 mainAxisAlignment: MainAxisAlignment.center,
                                                 crossAxisAlignment: CrossAxisAlignment.center,
                                                 children: [
                                                   Center(
                                                     child: SizedBox(
                                                         width: 180,
                                                         child: Image.asset(
                                                             Assets.newsFeedIsEmpty)),
                                                   ),
                                                   Text(
                                                     getLang(context, LangKey.noImages),
                                                     style: TextStyle(
                                                         fontSize: 20,
                                                         fontWeight: FontWeight.w600),
                                                   ),
                                                 ],
                                               ),
                                             ),
                                           if (selectedCategory == 0)
                                             Column(
                                               children: [
                                                 NotificationListener(
                                                   onNotification: (notification) {
                                                     if (notification
                                                     is ScrollStartNotification) {
                                                       if (state.GalleryPagination != null &&
                                                           state.GalleryPagination!
                                                               .next_page !=
                                                               null) {
                                                         final maxScroll = MainScrollGallery
                                                             .position.maxScrollExtent;
                                                         final currentScroll =
                                                             MainScrollGallery.offset;
                                                         if (currentScroll >=
                                                             maxScroll - (maxScroll / 20)) {
                                                           state.LoadingGallery =
                                                               StateEnum.start;
                                                           _bloc.add(getGallery(
                                                               context,
                                                               widget.arguments.userId,
                                                               state.GalleryPagination!
                                                                   .next_page ??
                                                                   0));
                                                         }
                                                       }
                                                     }
                                                     return true;
                                                   },
                                                   child: GridView.builder(
                                                     controller: MainScrollGallery,
                                                     padding:
                                                     EdgeInsets.symmetric(horizontal: 14),
                                                     itemCount: state.Gallery!.length,
                                                     shrinkWrap: true,
                                                     physics: BouncingScrollPhysics(),
                                                     itemBuilder: (context, index) {
                                                       return InkWell(
                                                         onTap: () {
                                                           Navigator.pushNamed(
                                                             context,
                                                             Routes.imageShow,
                                                             arguments: ImageArguments(
                                                                 imageList: state.Gallery!,
                                                                 selected: index),
                                                           );
                                                         },
                                                         child: Container(
                                                             height: 180,
                                                             clipBehavior: Clip.hardEdge,
                                                             decoration: BoxDecoration(
                                                               borderRadius:
                                                               BorderRadius.circular(10),
                                                             ),
                                                             child: state.Gallery![index].type == "VIDEO" ? VideoShowWidget(
                                                               attachment: state.Gallery![index],
                                                               isPaused: true,
                                                             ) : CachedNetworkImage(
                                                               imageUrl: state
                                                                   .Gallery![index].asset!,
                                                               fit: BoxFit.cover,
                                                             )
                                                         ),
                                                       );
                                                     },
                                                     gridDelegate:
                                                     SliverGridDelegateWithFixedCrossAxisCount(
                                                       mainAxisSpacing: 5,
                                                       crossAxisCount: 3,
                                                       crossAxisSpacing: 5,
                                                       childAspectRatio: 1,
                                                     ),
                                                   ),
                                                 ),
                                                 SizedBox(
                                                   height: 14,
                                                 ),
                                                 if (state.NewGalleryState ==
                                                     StateEnum.loading)
                                                   Center(
                                                     child: CircularProgressIndicator(
                                                       color: AppColors.font,
                                                     ),
                                                   ),
                                                 if (state.NewGalleryState !=
                                                     StateEnum.loading &&
                                                     (state.GalleryPagination != null &&
                                                         state.GalleryPagination!.next_page !=
                                                             null))
                                                   Center(
                                                     child: InkWell(
                                                       onTap: () {
                                                         state.LoadingGallery =
                                                             StateEnum.start;

                                                         _bloc.add(getGallery(
                                                             context,
                                                             widget.arguments.userId,
                                                             state.GalleryPagination!
                                                                 .next_page ??
                                                                 0));
                                                       },
                                                       child: Container(
                                                         padding: EdgeInsets.symmetric(
                                                             horizontal: 20, vertical: 7),
                                                         height: 35,
                                                         decoration: BoxDecoration(
                                                           boxShadow: [
                                                             BoxShadow(
                                                               color: AppColors.blackColor
                                                                   .withOpacity(0.15),
                                                               blurRadius: 2,
                                                               spreadRadius: 1,
                                                               offset: Offset(0, 2),
                                                             )
                                                           ],
                                                           color: AppColors.whiteColor,
                                                           borderRadius:
                                                           BorderRadius.circular(20),
                                                         ),
                                                         child: Text(
                                                           "Load More",
                                                           style: TextStyle(
                                                             color: AppColors.Grey,
                                                             fontSize: 13,
                                                             fontWeight: FontWeight.w400,
                                                           ),
                                                         ),
                                                       ),
                                                     ),
                                                   )
                                               ],
                                             ),


                                           if (selectedCategory == 2)
                                             Column(
                                               children: [
                                                 if (state.user!.type ==
                                                     AppLoginType.Business &&
                                                     !isEmptyWorkingList(state.user!))
                                                   Column(
                                                     children: [
                                                       Container(
                                                         clipBehavior: Clip.hardEdge,
                                                         margin: EdgeInsets.symmetric(
                                                             horizontal: 14),
                                                         padding: EdgeInsets.all(14),
                                                         decoration: BoxDecoration(
                                                             borderRadius:
                                                             BorderRadius.circular(10),
                                                             color: AppColors.whiteColor),
                                                         child: Column(
                                                           children: [
                                                             Row(
                                                               children: [
                                                                 Text(
                                                                   getLang(context,
                                                                       LangKey.WorkingHours),
                                                                   style: TextStyle(
                                                                       fontSize: 12,
                                                                       fontWeight:
                                                                       FontWeight.w600),
                                                                 ),
                                                               ],
                                                             ),
                                                             SizedBox(
                                                               height: 14,
                                                             ),
                                                             ListView.separated(
                                                                 physics:
                                                                 NeverScrollableScrollPhysics(),
                                                                 shrinkWrap: true,
                                                                 itemBuilder:
                                                                     (context, index) {
                                                                   return Row(
                                                                     children: [
                                                                       Container(
                                                                         width: 35,
                                                                         child: Text(
                                                                           workingList[index]
                                                                           ['name'],
                                                                           style: TextStyle(
                                                                               fontSize: 12),
                                                                         ),
                                                                       ),
                                                                       SizedBox(
                                                                         width: 14,
                                                                       ),
                                                                       Expanded(
                                                                           child:
                                                                           MySeparator()),
                                                                       SizedBox(
                                                                         width: 14,
                                                                       ),
                                                                       Container(
                                                                         width: 80,
                                                                         child: Text(
                                                                           workingList[index]
                                                                           ['value'],
                                                                           style: TextStyle(
                                                                               fontSize: 12),
                                                                         ),
                                                                       ),
                                                                     ],
                                                                   );
                                                                 },
                                                                 separatorBuilder:
                                                                     (context, index) {
                                                                   return SizedBox(height: 14);
                                                                 },
                                                                 itemCount:
                                                                 workingList.length),
                                                           ],
                                                         ),
                                                       ),

                                                       SizedBox(
                                                         height: 14,
                                                       ),
                                                     ],
                                                   ),


                                                 // salek about items started

                                                 AboutUserItem(title: getTrans(LangKey.BusinessName) , value: state.user!.name ?? "", isLocation: false),
                                                 AboutUserItem(title: getTrans(LangKey.Category) , value: state.user!.category?.title ?? "", isLocation: false),
                                                 AboutUserItem(title: getTrans(LangKey.Email) , value: state.user!.email ?? "", isLocation: false),
                                                 AboutUserItem(title: getTrans(LangKey.MobileNumber) , value: state.user!.phone_number ?? "", isLocation: false),
                                                 AboutUserItem(title: getTrans(LangKey.Bio) , value: state.user!.bio ?? "", isLocation: false),
                                                 AboutUserItem(title: "${getTrans(LangKey.Country)} ${getTrans(LangKey.City)}", value: "${state.user!.country?.name_en}_${state.user!.city?.name_en}", isLocation: false),

                                                 if( state.user!.lat != null || state.user!.lng != null)
                                                   AboutUserItem(
                                                       title: getTrans(LangKey.Location),
                                                       value: state.user!.address ?? "",
                                                       isLocation: true,
                                                       userName: state.user!.name!,
                                                       fullAddress: state.user!.address!,
                                                       lat: state.user!.lat!,
                                                       lng: state.user!.lng!
                                                   ),

                                                 // salek about items end

                                                 Container(
                                                   clipBehavior: Clip.hardEdge,
                                                   margin:
                                                   EdgeInsets.symmetric(horizontal: 14),
                                                   decoration: BoxDecoration(
                                                       borderRadius: BorderRadius.circular(10),
                                                       color: AppColors.whiteColor),
                                                   child: ListView.separated(
                                                     physics: BouncingScrollPhysics(),
                                                     padding: EdgeInsets.all(14),
                                                     shrinkWrap: true,
                                                     itemCount: aboutList.length + 1,
                                                     itemBuilder: (context, index) {
                                                       if (index == aboutList.length) {
                                                         return Row(
                                                           children: [
                                                             Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes.facebook)
                                                                   .length >
                                                                   0,
                                                               child: Expanded(
                                                                 child: InkWell(
                                                                   onTap: () async {
                                                                     final _url = Uri.parse(state
                                                                         .user!.links!
                                                                         .firstWhere((el) =>
                                                                     el.type ==
                                                                         LinksTypes
                                                                             .facebook)
                                                                         .link ??
                                                                         "");
                                                                     if (!await launchUrl(_url,
                                                                         mode: LaunchMode
                                                                             .externalApplication)) {
                                                                       // <--
                                                                       throw Exception(
                                                                           'Could not launch $_url');
                                                                     }
                                                                   },
                                                                   child: Container(
                                                                     height: 45,
                                                                     decoration: BoxDecoration(
                                                                       color: AppColors
                                                                           .whiteColor,
                                                                       borderRadius:
                                                                       BorderRadius
                                                                           .circular(5),
                                                                       border: Border.all(
                                                                           color: AppColors
                                                                               .lightGrey
                                                                               .withOpacity(
                                                                               0.5),
                                                                           width: 1),
                                                                     ),
                                                                     child: Row(
                                                                       mainAxisAlignment:
                                                                       MainAxisAlignment
                                                                           .spaceEvenly,
                                                                       children: [
                                                                         Container(
                                                                           height: 24,
                                                                           width: 24,
                                                                           child: Image.asset(
                                                                             Assets.facebook,
                                                                             fit: BoxFit.cover,
                                                                           ),
                                                                         ),
                                                                         Text(
                                                                           getLang(
                                                                               context,
                                                                               LangKey
                                                                                   .Facebook),
                                                                           style: TextStyle(
                                                                               fontSize: 12,
                                                                               color: AppColors
                                                                                   .Grey),
                                                                         )
                                                                       ],
                                                                     ),
                                                                   ),
                                                                 ),
                                                               ),
                                                             ),
                                                             Visibility(
                                                                 visible: state.user!.links!
                                                                     .where((el) =>
                                                                 el.type! ==
                                                                     LinksTypes
                                                                         .facebook)
                                                                     .length ==
                                                                     0,
                                                                 child: Spacer()),
                                                             Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes.facebook)
                                                                   .length >
                                                                   0,
                                                               child: SizedBox(
                                                                 width: 14,
                                                               ),
                                                             ),
                                                             Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes.youtube)
                                                                   .length >
                                                                   0,
                                                               child: Expanded(
                                                                 child: InkWell(
                                                                   onTap: () async {
                                                                     final _url = Uri.parse(state
                                                                         .user!.links!
                                                                         .firstWhere((el) =>
                                                                     el.type ==
                                                                         LinksTypes
                                                                             .youtube)
                                                                         .link ??
                                                                         "");
                                                                     if (!await launchUrl(_url,
                                                                         mode: LaunchMode
                                                                             .externalApplication)) {
                                                                       // <--
                                                                       throw Exception(
                                                                           'Could not launch $_url');
                                                                     }
                                                                   },
                                                                   child: Container(
                                                                     height: 45,
                                                                     decoration: BoxDecoration(
                                                                       color: AppColors
                                                                           .whiteColor,
                                                                       borderRadius:
                                                                       BorderRadius
                                                                           .circular(5),
                                                                       border: Border.all(
                                                                           color: AppColors
                                                                               .lightGrey
                                                                               .withOpacity(
                                                                               0.5),
                                                                           width: 1),
                                                                     ),
                                                                     child: Row(
                                                                       mainAxisAlignment:
                                                                       MainAxisAlignment
                                                                           .spaceEvenly,
                                                                       children: [
                                                                         Container(
                                                                           height: 24,
                                                                           width: 24,
                                                                           child: Image.asset(
                                                                             Assets.youtube,
                                                                             fit: BoxFit.cover,
                                                                           ),
                                                                         ),
                                                                         Text(
                                                                           getLang(
                                                                               context,
                                                                               LangKey
                                                                                   .Youtube),
                                                                           style: TextStyle(
                                                                               fontSize: 12,
                                                                               color: AppColors
                                                                                   .Grey),
                                                                         )
                                                                       ],
                                                                     ),
                                                                   ),
                                                                 ),
                                                               ),
                                                             ),
                                                             SizedBox(
                                                               width: 14,
                                                             ),
                                                             Visibility(
                                                                 visible: state.user!.links!
                                                                     .where((el) =>
                                                                 el.type! ==
                                                                     LinksTypes
                                                                         .youtube)
                                                                     .length ==
                                                                     0,
                                                                 child: Spacer()),
                                                             Visibility(
                                                               visible: state.user!.links!
                                                                   .where((el) =>
                                                               el.type! ==
                                                                   LinksTypes
                                                                       .instagram)
                                                                   .length >
                                                                   0,
                                                               child: Expanded(
                                                                 child: InkWell(
                                                                   onTap: () async {
                                                                     final _url = Uri.parse(state
                                                                         .user!.links!
                                                                         .firstWhere((el) =>
                                                                     el.type ==
                                                                         LinksTypes
                                                                             .instagram)
                                                                         .link ??
                                                                         "");
                                                                     if (!await launchUrl(_url,
                                                                         mode: LaunchMode
                                                                             .externalApplication)) {
                                                                       // <--
                                                                       throw Exception(
                                                                           'Could not launch $_url');
                                                                     }
                                                                   },
                                                                   child: Container(
                                                                     height: 45,
                                                                     decoration: BoxDecoration(
                                                                       color: AppColors
                                                                           .whiteColor,
                                                                       borderRadius:
                                                                       BorderRadius
                                                                           .circular(5),
                                                                       border: Border.all(
                                                                           color: AppColors
                                                                               .lightGrey
                                                                               .withOpacity(
                                                                               0.5),
                                                                           width: 1),
                                                                     ),
                                                                     child: Row(
                                                                       mainAxisAlignment:
                                                                       MainAxisAlignment
                                                                           .spaceEvenly,
                                                                       children: [
                                                                         Container(
                                                                           height: 24,
                                                                           width: 24,
                                                                           child: Image.asset(
                                                                             Assets.instagram,
                                                                             fit: BoxFit.cover,
                                                                           ),
                                                                         ),
                                                                         Text(
                                                                           getLang(
                                                                               context,
                                                                               LangKey
                                                                                   .Instagram),
                                                                           style: TextStyle(
                                                                               fontSize: 12,
                                                                               color: AppColors
                                                                                   .Grey),
                                                                         )
                                                                       ],
                                                                     ),
                                                                   ),
                                                                 ),
                                                               ),
                                                             ),
                                                             Visibility(
                                                                 visible: state.user!.links!
                                                                     .where((el) =>
                                                                 el.type! ==
                                                                     LinksTypes
                                                                         .instagram)
                                                                     .length ==
                                                                     0,
                                                                 child: Spacer()),
                                                           ],
                                                         );
                                                       } else {
                                                         return Column(
                                                           crossAxisAlignment:
                                                           CrossAxisAlignment.start,
                                                           children: [
                                                             Text(
                                                               aboutList[index]['name'],
                                                               style: TextStyle(
                                                                   fontSize: 10,
                                                                   color: AppColors.Grey),
                                                             ),
                                                             Text(
                                                               aboutList[index]['value'],
                                                               style: TextStyle(
                                                                   fontSize: 12,
                                                                   fontWeight:
                                                                   FontWeight.w600),
                                                             )
                                                           ],
                                                         );
                                                       }
                                                     },
                                                     separatorBuilder: (context, index) {
                                                       return Divider();
                                                     },
                                                   ),
                                                 ),
                                               ],
                                             ),

                                         ],

                                         if (widget.arguments.fromMain)
                                           SizedBox(
                                             height: 100,
                                           )
                                       ],
                                     ),
                                   );
                                 },
                                 childCount: 1,
                               ),
                             ),
                           ],
                         ),
                       ),
                     ),


                   ],
                 ),
              )
            );
          }
        },
      ),
    );
  }

  Container bottomNavigationBarWidget() {
    return Container(
      margin: EdgeInsets.only(left: 14, right: 14, bottom: 14),
      height: 70,
      decoration: BoxDecoration(
        color: AppColors.whiteColor,
        borderRadius: BorderRadius.circular(10),
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withOpacity(0.15),
            blurRadius: 2,
            spreadRadius: 1,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, Routes.mainPage);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.home,
                  size: 24,
                ),
                Text(
                  getLang(context, LangKey.Home),
                  style: TextStyle(fontSize: 12, color: AppColors.Grey),
                )
              ],
            ),
          ),
          InkWell(
            onTap: () {
              Navigator.pushNamed(context, Routes.notifications);
            },
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.notification,
                  size: 24,
                ),
                Text(
                  getLang(context, LangKey.Notifications),
                  style: TextStyle(fontSize: 12, color: AppColors.Grey),
                )
              ],
            ),
          ),
          InkWell(
            onTap: () {},
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SvgIcon(
                  SvgIcons.profileColored,
                  size: 24,
                ),
                Text(
                  getLang(context, LangKey.Profile),
                  style: TextStyle(fontSize: 12, color: AppColors.font),
                )
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<dynamic> optionsrofile(BuildContext context, UserModel user) {
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      context: context,
      builder: (context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return Container(
              clipBehavior: Clip.hardEdge,
              padding: EdgeInsets.symmetric(horizontal: 5),
              //height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: ListView(
                shrinkWrap: true,
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                children: [
                  ButomModelSheetHeader(
                    context,
                    getLang(context, LangKey.Options),
                  ),
                  SizedBox(
                    height: 8,
                  ),
                  InkWell(
                    onTap: () {
                      Navigator.pop(context);
                      Navigator.pushNamed(context, Routes.imageShow,
                          arguments: ImageArguments(imageList: [
                            AttachmentResModel(
                                asset: user.avatar!, type: 'image'),
                          ], selected: 0));
                    },
                    overlayColor:
                        MaterialStateProperty.all(AppColors.transparent),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Text(
                        getLang(context, LangKey.ViewProfilePicture),
                        style: TextStyle(
                          fontWeight: FontWeight.w400,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: user.story_count != null && user.story_count! > 0,
                    child: Divider(
                      thickness: 1,
                    ),
                  ),
                  Visibility(
                    visible: user.story_count != null && user.story_count! > 0,
                    child: InkWell(
                      onTap: () {
                        Navigator.of(context).pop();
                        Navigator.pushNamed(
                          context,
                          Routes.storyDetails,
                          arguments: FileArguments(
                            pickedFile: null,
                            Info: null,
                            userId: user.id, // 44,
                          ),
                        );
                      },
                      overlayColor:
                          MaterialStateProperty.all(AppColors.transparent),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Text(
                          getLang(context, LangKey.ViewStory),
                          style: TextStyle(
                            fontWeight: FontWeight.w400,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (user.id == currentUser.id && currentUser.type == AppLoginType.Business)
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Divider(
                          thickness: 1,
                        ),
                        Row(
                          children: [
                            InkWell(
                              overlayColor: MaterialStateProperty.all(
                                  AppColors.transparent),
                              onTap: () {
                                if (currentUser.type != AppLoginType.Business)
                                  return;
                                createStory(context);
                              },
                              child: Padding(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                child: Text(
                                  getLang(context, LangKey.AddStory),
                                  style: TextStyle(
                                    fontWeight: FontWeight.w400,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<dynamic> showAlertDialog(BuildContext context, UserModel user) {
    return showModalBottomSheet(
        isScrollControlled: true,
        useSafeArea: true,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(10),
            topRight: Radius.circular(10),
          ),
        ),
        clipBehavior: Clip.hardEdge,
        context: context,
        builder: (context1) {
          return ListView(
            padding: EdgeInsets.symmetric(horizontal: 14, vertical: 24),
            shrinkWrap: true,
            children: [
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  SvgIcon(
                    SvgIcons.infoColored,
                    size: 60,
                  ),
                  SizedBox(
                    height: 14,
                  ),
                  Text(
                    getLang(context, LangKey.Alert),
                    style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                  ),
                  SizedBox(
                    height: 5,
                  ),
                  Text(
                    getLang(context, LangKey.YoureAboutToUnfollowThisAccount),
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 18, color: AppColors.Grey),
                  ),
                  SizedBox(
                    height: 24,
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: CustomeElevatedButton(
                          text: getLang(context, LangKey.Cancel),
                          vPadding: 14,
                          type: 3,
                          color: AppColors.whiteColor,
                          fontColor: AppColors.font,
                          onPressedFun: () {
                            Navigator.pop(context);
                          },
                        ),
                      ),
                      SizedBox(
                        width: 14,
                      ),
                      Expanded(
                        child: CustomeElevatedButton(
                          text: getLang(context, LangKey.Unfollow),
                          type: 4,
                          color: AppColors.redColor,
                          fontColor: AppColors.whiteColor,
                          onPressedFun: () {
                            Navigator.pop(context);

                            _bloc.add(
                                UnFollow(context, user.id!, currentUser.id!));
                          },
                        ),
                      )
                    ],
                  )
                ],
              ),
            ],
          );
        });
  }

  bool loadDef(UserModel _user) {
    if (_user.id == currentUser.id) {
      _user = LocalStorageService().loadUserModel()!;
    }
    aboutList = [
      {
        'name': (_user.type == AppLoginType.Business)
            ? getLang(context, LangKey.BusinessName)
            : getLang(context, LangKey.FullName),
        'value': _user.name!
      },
      if (_user.type == AppLoginType.Business)
        {
          'name': getLang(context, LangKey.Category),
          'value': _user.category == null ? '' : _user.category!.title
        },
      if (_user.email != null && _user.email != '')
        {'name': getLang(context, LangKey.Email), 'value': _user.email!},
      if (_user.phone_number != null && _user.phone_number != '')
        {
          'name': getLang(context, LangKey.MobileNumber),
          'value': _user.phone_number ?? ''
        },
      if (_user.links != null &&
          _user.links!.length > 0 &&
          _user.links!.contains((el) => el.type! == LinksTypes.website))
        {
          'name': getLang(context, LangKey.Website),
          'value': _user.links!
              .firstWhere((el) => el.type! == LinksTypes.website)
              .link
        },
      if (_user.links != null &&
          _user.links!.length > 0 &&
          _user.links!.contains((el) => el.type! == LinksTypes.linktree))
        {
          'name': getLang(context, LangKey.Linktree),
          'value': _user.links!
              .firstWhere((el) => el.type! == LinksTypes.linktree)
              .link
        },
      if (_user.bio != null && _user.bio != '')
        {'name': getLang(context, LangKey.Bio), 'value': _user.bio ?? ''},
      if (_user.country != null)
        {
          'name': getLang(context, LangKey.Location),
          'value': _user.country == null
              ? ''
              : isArabic
                  ? _user.country!.name_ar! + '_' + _user.city!.name_ar!
                  : _user.country!.name_en! + '_' + _user.city!.name_en!
        },
      if (_user.address != null && _user.address != '')
        {
          'name': getLang(context, LangKey.Address),
          'value': _user.address ?? ''
        },
      if (_user.overview != null && _user.overview != '')
        {
          'name': getLang(context, LangKey.Overview),
          'value': _user.overview ?? ''
        }
    ];

    if (_user.periods != null) {
      for (var i = 0; i < _user.periods!.length; i++) {
        switch (_user.periods![i].day) {
          case Days.sun:
            workingList[0]['name'] = Days.sun.toUpperCase();
            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[0]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[0]['value'] = op + ' - ' + cl;
            }
            break;

          case Days.mon:
            workingList[1]['name'] = Days.mon.toUpperCase();
            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[1]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[1]['value'] = op + ' - ' + cl;
            }
            break;

          case Days.tue:
            workingList[2]['name'] = Days.tue.toUpperCase();

            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[2]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[2]['value'] = op + ' - ' + cl;
            }
            break;

          case Days.wed:
            workingList[3]['name'] = Days.wed.toUpperCase();

            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[3]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[3]['value'] = op + ' - ' + cl;
            }
            break;

          case Days.thu:
            workingList[4]['name'] = Days.thu.toUpperCase();

            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[4]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[4]['value'] = op + ' - ' + cl;
            }
            break;

          case Days.fri:
            workingList[5]['name'] = Days.fri.toUpperCase();

            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[5]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[5]['value'] = op + ' - ' + cl;
            }
            break;

          case Days.sat:
            workingList[6]['name'] = Days.sat.toUpperCase();

            if ((_user.periods![i].open == null ||
                    _user.periods![i].open == '') &&
                (_user.periods![i].close == null ||
                    _user.periods![i].close == ''))
              workingList[6]['value'] = '';
            else {
              String op = _user.periods![i].open ?? '';
              String cl = _user.periods![i].close ?? '';
              workingList[6]['value'] = op + ' - ' + cl;
            }
            break;
          default:
        }
      }
    }
    return true;
  }

  bool isEmptyWorkingList(UserModel _user) {
    if (_user.periods == null || _user.periods!.length == 0) return true;
    return _user.periods!
            .where((el) =>
                (el.open == null || el.open == '') &&
                (el.close == null || el.close == ''))
            .toList()
            .length ==
        _user.periods!.length;
  }

  Future<dynamic> createStory(BuildContext context) {
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      context: context,
      builder: (context1) {
        return StatefulBuilder(
          builder: (BuildContext context1, StateSetter setState) {
            return Container(
              clipBehavior: Clip.hardEdge,
              padding: EdgeInsets.symmetric(horizontal: 5),
              //height: 240,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3), right: Radius.circular(3)),
              ),
              child: ListView(
                shrinkWrap: true,
                physics: BouncingScrollPhysics(),
                padding: EdgeInsets.all(24),
                children: [
                  ButomModelSheetHeader(
                      context, getLang(context, LangKey.CreateStory)),
                  SizedBox(
                    height: 24,
                  ),
                  ListTile(
                    shape: Border(
                      bottom: BorderSide(
                        width: 1,
                        color: AppColors.lightGrey.withOpacity(0.3),
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      // FilePickerResult? result = await FilePicker.platform
                      //     .pickFiles(type: FileType.custom, allowedExtensions: [
                      //   "mp4",
                      //   "png",
                      //   "jpg",
                      //   "jpeg",
                      //   "3gp"
                      // ]);
                      XFile? result = await ImagePicker().pickMedia();
                      if (result != null) {

                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: result,
                              mediaType: MediaTypes.story),
                        );
                      }
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.collections_outlined,
                      color: AppColors.font,
                      size: 30,
                    ),
                    title: Text(
                      getLang(context, LangKey.FromGallery),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  ListTile(
                    shape: Border(
                      bottom: BorderSide(
                        width: 1,
                        color: AppColors.lightGrey.withOpacity(0.3),
                      ),
                    ),
                    onTap: () async {
                      Navigator.pop(context);
                      final pickedFile = await ImagePicker()
                          .pickVideo(source: ImageSource.camera);
                      if (pickedFile != null)
                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: pickedFile,
                              mediaType: MediaTypes.story),
                        );
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: SvgIcon(
                      SvgIcons.story,
                      size: 30,
                    ),
                    title: Text(
                      getLang(context, LangKey.CaptureVideo),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  ListTile(
                    onTap: () async {
                      Navigator.pop(context);
                      final pickedFile = await ImagePicker()
                          .pickImage(source: ImageSource.camera);
                      if (pickedFile != null)
                        Navigator.pushNamed(
                          context,
                          Routes.createStory,
                          arguments: FileArguments(
                              pickedFile: pickedFile,
                              mediaType: MediaTypes.story),
                        );
                    },
                    contentPadding: EdgeInsets.zero,
                    leading: SvgIcon(
                      SvgIcons.camera,
                      size: 30,
                    ),
                    title: Text(
                      getLang(context, LangKey.TakeAPhoto),
                      style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<XFile?> _getXFile(FilePickerResult? result) async {
    if (result != null) {
      final chosenFile = result.files.first;
      if (chosenFile.path != null) {
        // Android, iOS, Desktop
        return XFile(chosenFile.path!);
      } else {
        // Web
        return XFile.fromData(
          chosenFile.bytes!,
          name: chosenFile.name,
        );
      }
    }
    return null;
  }

  Future<dynamic> UpdatePost(
      BuildContext context, MediaModel currentPost, ProfileState state) {
    /*
    setState(() {
      state.AtSignUsersListHeight = 0;
      state.AtSignUsersListTopPostion = 148;
    });
    */

    TextEditingController? PostContentController =
        new TextEditingController(text: currentPost.content);
    context.read<ProfileBloc>().add(SetAtSignUsersList(0, 148));
    context.read<ProfileBloc>().add(SetCurrentKey(""));
    return showModalBottomSheet(
      isScrollControlled: true,
      useSafeArea: true,
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      builder: (context) {
        return BlocProvider.value(
          value: _bloc,
          child: BlocBuilder<ProfileBloc, ProfileState>(
            builder: (context, state) {
              return Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Container(
                    clipBehavior: Clip.hardEdge,
                    padding: EdgeInsets.only(
                      right: 5,
                      left: 5,
                      bottom: MediaQuery.of(context).viewInsets.bottom,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.horizontal(
                        left: Radius.circular(10),
                        right: Radius.circular(10),
                      ),
                      color: AppColors.whiteColor,
                    ),
                    child: ListView(
                      shrinkWrap: true,
                      physics: BouncingScrollPhysics(),
                      padding: EdgeInsets.all(24),
                      children: [
                        ButomModelSheetHeader(
                            context, getLang(context, LangKey.UpdatePost)),
                        SizedBox(
                          height: 24,
                        ),
                        Row(
                          children: [
                            Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(27.5)),
                              child: CircleAvatar(
                                  backgroundColor: AppColors.lightGrey1,
                                  radius: 27.5,
                                  child: CachedNetworkImage(
                                    imageUrl: state.user!.avatar!,
                                  )
                                  //Image.asset(Assets.company),
                                  ),
                            ),
                            SizedBox(
                              width: 15,
                            ),
                            Text(
                              state.user!.name!,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        SizedBox(
                          height: 14,
                        ),
                        BlocBuilder<ProfileBloc, ProfileState>(
                          builder: (context, state1) {
                            return CustomTextFormField(
                              type: 3,
                              controller: PostContentController,
                              labelText: "",
                              maxLines: null,
                              validatorFun: (p0) {
                                return "";
                              },
                              onDetectionTypedFun: (p0) {
                                print(p0);
                                state.currentKey = p0!;
                                //context.read<HomeBlocs>().add(SetCurrentKey(p0!));
                                print(state.currentKey);
                                if (p0.contains('@') &&
                                    state.AtSignUsersListHeight == 0) {
                                  //setState(() {
                                  state.AtSignUsersListHeight = 150;
                                  state.AtSignUsersListTopPostion = 0;
                                  //context.read<HomeBlocs>().add(SetAtSignUsersList(150, 0));
                                  //});
                                }
                                if (p0.contains('@')) {
                                  state.FilteredUsersList = state.usersList!
                                      .where((element) => element
                                          .toLowerCase()
                                          .contains(state.currentKey
                                              .toLowerCase()
                                              .replaceAll('@', '')
                                              .replaceAll(' ', '')))
                                      .toList();

                                  if (state.FilteredUsersList!.length == 0) {
                                    state.AtSignUsersListHeight = 0;
                                    state.AtSignUsersListTopPostion = 148;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                  } else if (state.FilteredUsersList!.length ==
                                      1) {
                                    state.AtSignUsersListHeight = 40;
                                    state.AtSignUsersListTopPostion = 108;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(40, 108));
                                  } else if (state.FilteredUsersList!.length ==
                                      2) {
                                    state.AtSignUsersListHeight = 78;
                                    state.AtSignUsersListTopPostion = 70;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(78, 70));
                                  } else if (state.FilteredUsersList!.length ==
                                      3) {
                                    state.AtSignUsersListHeight = 115;
                                    state.AtSignUsersListTopPostion = 33;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(115, 33));
                                  } else {
                                    state.AtSignUsersListHeight = 148;
                                    state.AtSignUsersListTopPostion = 0;
                                    //context.read<HomeBlocs>().add(SetAtSignUsersList(148, 0));
                                  }

                                  //setState(() {});
                                }
                                //context.read<HomeBlocs>().add(Emit());
                                return "";
                              },
                              onDetectionFinishedFun: () {
                                print("Finished");

                                //setState(() {
                                state.AtSignUsersListHeight = 0;
                                state.AtSignUsersListTopPostion = 148;
                                //});

                                //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                context.read<ProfileBloc>().add(Emit());
                              },
                            );
                          },
                        ),
                        SizedBox(
                          height: 20,
                        ),
                        BlocBuilder<ProfileBloc, ProfileState>(
                          builder: (context, state1) {
                            return CustomeElevatedButton(
                                text: getLang(context, LangKey.UpdatePost),
                                type: 3,
                                child: state1.LoadingUpdate!
                                    ? SizedBox(
                                        height: 25,
                                        width: 25,
                                        child: CircularProgressIndicator(
                                          color: AppColors.whiteColor,
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : null,
                                onPressedFun: () async {
                                  if (state1.LoadingUpdate!) {
                                    return;
                                  }
                                  String caption = PostContentController.text;
                                  List<TagModel> Tags =
                                      Tag.GetTagsFromCaption(caption);
                                  BlocProvider.of<ProfileBloc>(context).add(
                                    UpdatePostEvent(context, currentPost.id!,
                                        caption, Tags),
                                  );
                                });
                          },
                        ),
                      ],
                    ),
                  ),
                  BlocBuilder<ProfileBloc, ProfileState>(
                    builder: (context, state1) {
                      return Positioned(
                        top: 0,
                        width: MediaQuery.of(context).size.width,
                        child: AnimatedContainer(
                          duration: Duration(milliseconds: 250),
                          margin: EdgeInsets.only(
                            right: 60,
                            left: 60,
                            top: state.AtSignUsersListTopPostion,
                          ),
                          height: state.AtSignUsersListHeight,
                          decoration: BoxDecoration(
                              color: AppColors.whiteColor,
                              border: Border.all(color: AppColors.lightGrey),
                              borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(8),
                                topRight: Radius.circular(8),
                              )),
                          child: ListView.separated(
                            physics: BouncingScrollPhysics(),
                            padding: EdgeInsets.only(top: 5),
                            itemBuilder: (context, index) {
                              return InkWell(
                                onTap: () {
                                  PostContentController
                                      .text = PostContentController.text
                                          .replaceAll(state.currentKey,
                                              " @${state.FilteredUsersList![index]} ")
                                          .trim() +
                                      " ";
                                  PostContentController.selection =
                                      TextSelection.fromPosition(TextPosition(
                                          offset: PostContentController
                                              .text.length));
                                  state.AtSignUsersListHeight = 0;
                                  state.AtSignUsersListTopPostion = 148;
                                  state.currentKey = "";
                                  //context.read<HomeBlocs>().add(SetAtSignUsersList(0, 148));
                                  //context.read<HomeBlocs>().add(SetCurrentKey(""));
                                  //setState(() {});
                                  context.read<ProfileBloc>().add(Emit());
                                },
                                child: Container(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
                                  child: Text(
                                    state.FilteredUsersList![index],
                                    style: TextStyle(
                                      color: AppColors.blackColor,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              );
                            },
                            separatorBuilder: (context, index) {
                              return Divider(
                                height: 3,
                              );
                            },
                            itemCount: state.FilteredUsersList == null
                                ? 0
                                : state.FilteredUsersList!.length,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}
