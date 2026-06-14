// ignore_for_file: deprecated_member_use

import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'dart:ui';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:dotted_border/dotted_border.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/Tag.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main.dart';
import 'package:hashi/main_sdk/apis/Background_sevice/back_service.dart';
import 'package:hashi/main_sdk/apis/Story/MediaTypes.dart';
import 'package:hashi/main_sdk/apis/Story/models/MentionModel.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/TagModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/CreateStoryPage/bloc/create_story_bloc.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_blocs.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_events.dart';
import 'package:hashi/ui/Pages/Home/bloc/Home_states.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_bloc.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_event.dart';
import 'package:hashi/ui/Pages/MainPage/bloc/add_post_state.dart';
import 'package:hashi/ui/Pages/ReelDetails/bloc/reel_bloc.dart';
import 'package:hashi/ui/Pages/ReelDetails/bloc/reel_event.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customVideoView.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';
import 'package:image_picker/image_picker.dart';
import 'package:mime/mime.dart';
import 'package:workmanager/workmanager.dart';

class CreateFeedContent extends StatefulWidget {
  final BuildContext homeContext;
  final bool isAdd;
  final UserModel currentUser;
  final AddPostBloc bloc;
  final HomeBlocs? bloc1;
  final CreateStoryBloc? bloc2;
  final ReelBloc? bloc3;
  final TextEditingController PostContentController;
  final MediaModel? currentMedia;
  final String? type;
  final XFile? pickedFile;
  final Duration? duration;
  CreateFeedContent({
    required this.homeContext,
    required this.currentUser,
    this.isAdd = false,
    required this.bloc,
    this.bloc1,
    this.bloc2,
    this.bloc3,
    required this.PostContentController,
    this.currentMedia,
    this.type,
    this.pickedFile,
    this.duration,
  });

  @override
  State<CreateFeedContent> createState() => CreateFeedContentState();
}

//TextEditingController PostContentController = new TextEditingController(text: "");
int textCurrentLength = 0;
bool start = false;
bool delete = false;

class CreateFeedContentState extends State<CreateFeedContent> {
  List<Map<String, dynamic>>? imageList = [];
  List<MentionModel> MentionsList = [];
  ReceivePort? _receivePort;
  bool isArabic = LocalStorageService().language == 'ar';
  late GlobalKey<AnimatedListState> listKey = GlobalKey<AnimatedListState>();
  ScrollController mentionListController = new ScrollController();
  String caption = "";
  @override
  void initState() {
    if (widget.currentMedia != null) {
      MentionsList.addAll((widget.currentMedia!.mentions ?? [])
          .map((e) => MentionModel(
              id: e['id'].toString(), source_text: "@${e['source_text']}"))
          .toList());
      print(MentionsList);
    }
    initForegroundTask();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.type != null) {
      caption = getLang(context, LangKey.WriteACaption);
      if (widget.type == MediaTypes.reel && !widget.isAdd) {
        caption = getLang(context, LangKey.UpdateReel);
      }
    } else {
      if (widget.isAdd) {
        caption = getLang(context, LangKey.StartPost);
      } else {
        caption = getLang(context, LangKey.UpdatePost);
      }
    }
    return BlocProvider.value(
      value: widget.bloc,
      child: BlocProvider(
        create: (context) => AddPostBloc(),
        child: BlocBuilder<HomeBlocs, HomeStates>(
          builder: (context, state) {
            return BlocListener<AddPostBloc, AddPostState>(
              listener: (context, state1) {
                if (state1.mentionsList.length == 0) {
                  state.AtSignUsersListHeight = 0;
                  state.AtSignUsersListTopPostion = 148;
                } else if (state1.mentionsList.length == 1) {
                  state.AtSignUsersListHeight = 40;
                  state.AtSignUsersListTopPostion = 108;
                } else if (state1.mentionsList.length == 2) {
                  state.AtSignUsersListHeight = 78;
                  state.AtSignUsersListTopPostion = 70;
                } else if (state1.mentionsList.length == 3) {
                  state.AtSignUsersListHeight = 115;
                  state.AtSignUsersListTopPostion = 33;
                } else {
                  state.AtSignUsersListHeight = 148;
                  state.AtSignUsersListTopPostion = 0;
                }
              },
              child: BlocBuilder<AddPostBloc, AddPostState>(
                builder: (context, state1) {
                  ClearPhotoList(state1);
                  return StatefulBuilder(
                    builder: (BuildContext context1, StateSetter setState) {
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
                                ButomModelSheetHeader(context, caption),
                                SizedBox(
                                  height: 24,
                                ),
                                Row(
                                  children: [
                                    Container(
                                      clipBehavior: Clip.hardEdge,
                                      decoration: BoxDecoration(
                                          borderRadius:
                                              BorderRadius.circular(27.5)),
                                      child: CircleAvatar(
                                          backgroundColor: AppColors.lightGrey1,
                                          radius: 27.5,
                                          child: CachedNetworkImage(
                                            imageUrl:
                                                widget.currentUser.avatar!,
                                          )
                                          //Image.asset(Assets.company),
                                          ),
                                    ),
                                    SizedBox(
                                      width: 15,
                                    ),
                                    Text(
                                      widget.currentUser.name!,
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 15,
                                ),
                                PostContentInput(state, context),
                                Visibility(
                                  visible: widget.isAdd && widget.type == null,
                                  child: postPhotoes(context),
                                ),
                                Visibility(
                                  visible: !widget.isAdd || widget.type != null,
                                  child: SizedBox(
                                    height: 20,
                                  ),
                                ),
                                PublishButton(
                                    context, widget.isAdd, state1, state),
                              ],
                            ),
                          ),
                          Positioned(
                            top: 0,
                            width: MediaQuery.of(context).size.width,
                            child: mentionListWidget(context, state, state1),
                          ),
                        ],
                      );
                    },
                  );
                },
              ),
            );
          },
        ),
      ),
    );
  }

  void ClearPhotoList(AddPostState state) {
    if (state.currentState == StateEnum.Success) {
      imageList = [];
    }
  }

  Container postPhotoes(BuildContext context) {
    return Container(
      height: 50,
      margin: EdgeInsets.only(top: 14, bottom: 24),
      child: Row(
        textDirection: !isArabic ? TextDirection.rtl : TextDirection.ltr,
        children: [
          InkWell(
            onTap: () async {
              addPhotoBottomSheet(context);
            },
            child: DottedBorder(
              borderType: BorderType.RRect,
              color: AppColors.font,
              padding: EdgeInsets.zero,
              radius: Radius.circular(5),
              strokeWidth: 2,
              child: Container(
                height: 50,
                width: 50,
                decoration: BoxDecoration(
                    color: AppColors.font.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(5),
                    border: Border.all(color: AppColors.whiteColor)),
                child: Center(
                  child: SvgIcon(
                    SvgIcons.addRoundedFilled,
                    size: 24,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: 1,
          ),
          BlocBuilder<AddPostBloc, AddPostState>(builder: (context, state) {
            return Expanded(
              child: AnimatedList(
                  key: listKey,
                  reverse: true,
                  physics: BouncingScrollPhysics(),
                  scrollDirection: Axis.horizontal,
                  initialItemCount: imageList!.length,
                  itemBuilder: (context1, index, animation) {
                    if (imageList!.length == 0) {
                      return SizedBox();
                    } else {
                      return animatedbuild(
                          imageList![index], animation, index, state);
                    }
                  }),
            );
          })
        ],
      ),
    );
  }

  Future<dynamic> addPhotoBottomSheet(BuildContext context) {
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
        return BlocProvider.value(
          value: widget.bloc,
          child: StatefulBuilder(
            builder: (BuildContext context1, StateSetter setState) {
              return Container(
                clipBehavior: Clip.hardEdge,
                padding: EdgeInsets.symmetric(horizontal: 5),
                //height: 240,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.horizontal(
                    left: Radius.circular(3),
                    right: Radius.circular(3),
                  ),
                ),
                child: BlocBuilder<AddPostBloc, AddPostState>(
                  builder: (context, state) {
                    return ListView(
                      shrinkWrap: true,
                      physics: BouncingScrollPhysics(),
                      padding: EdgeInsets.all(24),
                      children: [
                        ListTile(
                          shape: Border(
                            bottom: BorderSide(
                              width: 1,
                              color: AppColors.lightGrey.withOpacity(0.3),
                            ),
                          ),
                          onTap: () async {
                            Navigator.pop(context);


                            // فحص imageList للتحقق مما إذا كانت هناك صورة بالفعل
                            final hasImage = imageList?.any((item) => item["img"] is Image) ?? false;

                            if (!hasImage) {
                              // إذا لم يكن هناك صورة، قم باستدعاء _uploadImages لإضافة صورة جديدة
                              _uploadImages(false, state);
                            } else {
                              // إذا كان هناك صورة بالفعل
                              Fluttertoast.showToast(msg: getLang(context, LangKey.onlyUploadOneImage));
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


                            // فحص imageList للتحقق مما إذا كان هناك فيديو بالفعل
                            final hasVideo = imageList?.any((item) => item["img"] == '' && item["imageFile"] != null) ?? false;

                            if (!hasVideo) {
                              // إذا لم يكن هناك فيديو، قم باستدعاء _uploadImages لإضافة فيديو جديد
                              _uploadImages(true, state, isVideo: true);
                            } else {
                              // إذا كان هناك فيديو بالفعل
                              Fluttertoast.showToast(msg: getLang(context, LangKey.onlyUploadOneVideo));
                            }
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
                            _uploadImages(true, state);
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
                    );
                  },
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget animatedbuild(
      var item, Animation<double> animation, int index, AddPostState state) {
    return SizeTransition(
      sizeFactor: animation,
      child: Container(
        height: 53,
        width: 53,
        margin:
            !isArabic ? EdgeInsets.only(right: 14) : EdgeInsets.only(left: 14),
        decoration: BoxDecoration(
          color: AppColors.lightGrey,
          borderRadius: BorderRadius.circular(5),
        ),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Container(
                clipBehavior: Clip.hardEdge,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(5),
                ),
                child: item['img'] != ''
                    ? item['img']
                    : CustomVideoView(video: item['imageFile'])),
            Positioned(
              width: 22,
              height: 22,
              top: 0,
              right: 0,
              child: InkWell(
                onTap: () {
                  removeSingleItems(index, state);
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(8),
                    topRight: Radius.circular(5),
                    bottomRight: Radius.circular(8),
                  ),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(
                      sigmaX: 15.0,
                      sigmaY: 15.0,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(2.0),
                      child: SvgIcon(SvgIcons.closeBtnWhite),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  _uploadImages(bool IsCamera, AddPostState state,
      {bool isVideo = false}) async {
    if (IsCamera) {
      XFile? pickedFile;
      if (isVideo) {
        pickedFile = await ImagePicker().pickVideo(source: ImageSource.camera);
      } else {
        pickedFile = await ImagePicker().pickImage(source: ImageSource.camera);
      }
      if (pickedFile != null) {
        File imageFile = File(pickedFile.path);

        insertSingleItem(imageFile, pickedFile, state);
        setState(() {});
      }
    } else {
      List<XFile>? pickedFiles = await ImagePicker().pickMultipleMedia();
      removeAllItems(state);
      for (int i = 0; i < pickedFiles.length; i++) {
        File imageFile = File(pickedFiles[i].path);
        insertSingleItem(
          imageFile,
          pickedFiles[i],
          state,
        );
      }
      setState(() {});
    }
  }

  void insertSingleItem(File imageFile, XFile file, AddPostState state) {
    final mimetype = lookupMimeType(file.path);
    if (mimetype!.toLowerCase().startsWith('video') ||
        mimetype.toLowerCase().startsWith('image')) {
      if (mimetype.toLowerCase().startsWith('video')) {
        imageList!.add(
          {"img": '', "imageFile": imageFile, "XFile": file, "width": 95.00},
        );
      } else {
        imageList!.add(
          {
            "img": Image.file(
              imageFile,
              fit: BoxFit.cover,
            ),
            "imageFile": imageFile,
            "XFile": file,
            "width": 95.00
          },
        );
      }

      listKey.currentState!.insertItem(imageList!.length - 1);
    }
  }

  void removeSingleItems(int index, AddPostState state) {
    var item = imageList!.removeAt(index);
    AnimatedRemovedItemBuilder builder = (context, animation) {
      return animatedbuild(item, animation, index, state);
    };
    listKey.currentState!.removeItem(index, builder);
  }

  void removeAllItems(AddPostState state) {
    if (imageList!.length > 0) {
      imageList!.clear();
      listKey.currentState!.removeAllItems(
        (context, animation) {
          return Container();
        },
      );
    }
  }

  CustomTextFormField PostContentInput(HomeStates state, BuildContext context) {
    return CustomTextFormField(
      type: 3,
      controller: widget.PostContentController,
      labelText: "",
      maxLines: null,
      validatorFun: (p0) {
        return "";
      },
      onChangeFun: (p0) {
        if (textCurrentLength > widget.PostContentController.text.length) {
          textCurrentLength = widget.PostContentController.text.length;
          int cuurentPosition =
              widget.PostContentController.selection.baseOffset;
          for (var i = cuurentPosition - 1; i >= 0; i--) {
            if (widget.PostContentController.text[i] == " " ||
                widget.PostContentController.text[i] == "\n") {
              break;
            } else if (widget.PostContentController.text[i] == "@") {
              int endForeDelete = textCurrentLength;
              print(state.currentKey);
              for (var j = i; j < textCurrentLength; j++) {
                if (widget.PostContentController.text[j] == " " ||
                    widget.PostContentController.text[j] == "\n") {
                  endForeDelete = j;
                  break;
                }
              }
              widget.PostContentController.text = widget
                  .PostContentController.text
                  .replaceRange(i, endForeDelete, "");
              widget.PostContentController.selection =
                  TextSelection.fromPosition(TextPosition(offset: i));
              textCurrentLength = widget.PostContentController.text.length;
              break;
            }
          }
          state.AtSignUsersListHeight = 0;
          state.AtSignUsersListTopPostion = 148;
          context.read<HomeBlocs>().add(Emit());
        } else {
          textCurrentLength = widget.PostContentController.text.length;
          if (p0 != null) {
            if (p0.trim().endsWith('@')) {
              start = true;
              state.currentKey = '@';
              if (p0.contains('@') && state.AtSignUsersListHeight == 0) {
                state.AtSignUsersListHeight = 150;
                state.AtSignUsersListTopPostion = 0;
                context.read<HomeBlocs>().add(Emit());
              }

              BlocProvider.of<AddPostBloc>(context)
                  .add(GetMentionsList(context, 1, ''));
            }
          }
        }
        return "";
      },
      onDetectionTypedFun: (p0) {
        state.currentKey = p0!.trim();
        if (textCurrentLength <= widget.PostContentController.text.length &&
            start) {
          if (p0.contains('@') && state.AtSignUsersListHeight == 0) {
            state.AtSignUsersListHeight = 150;
            state.AtSignUsersListTopPostion = 0;
            context.read<HomeBlocs>().add(Emit());
          }
          if (p0.contains('@')) {
            if (delete) {
              delete = false;
            } else {
              String key = p0.replaceAll('@', '').split('_').last.trim();
              if (key.length > 0) {
                BlocProvider.of<AddPostBloc>(context)
                    .add(GetMentionsList(context, 1, key));
              }
            }
          }
        }
        return "";
      },
      onDetectionFinishedFun: () {
        start = false;
        state.AtSignUsersListHeight = 0;
        state.AtSignUsersListTopPostion = 148;
        context.read<HomeBlocs>().add(Emit());
      },
    );
  }

  CustomeElevatedButton PublishButton(
      BuildContext context, bool isAdd, AddPostState state1, HomeStates state) {
    String text = "";
    if (widget.type != null) {
      text = getLang(context, LangKey.Publish);
      if (widget.type == MediaTypes.reel && !widget.isAdd) {
        text = getLang(context, LangKey.UpdateReel);
      }
    } else {
      if (widget.isAdd) {
        text = getLang(context, LangKey.Publish);
      } else {
        text = getLang(context, LangKey.UpdatePost);
      }
    }
    return CustomeElevatedButton(
      text: text,
      type: 3,
      child: state1.currentState == StateEnum.loading ||
              (state.LoadingUpdate ?? false)
          ? SizedBox(
              height: 21,
              width: 21,
              child: CircularProgressIndicator(
                color: AppColors.whiteColor,
                strokeWidth: 2,
              ),
            )
          : null,
      onPressedFun: () async {
        if (state1.currentState == StateEnum.loading) {
          return;
        }
        String caption = widget.PostContentController.text;

        List<XFile> pickedFiles = [];
        for (var i = 0; i < imageList!.length; i++) {
          pickedFiles.add(imageList![i]['XFile']);
        }
        List<TagModel> Tags = Tag.GetTagsFromCaption(caption);
        List<MentionModel> Mentions = [];
        for (var element in MentionsList) {
          if (caption.contains(element.source_text ?? '')) {
            if (Mentions.where((e) => e.id == element.id).isEmpty) {
              Mentions.add(element);
            }
          }
        }
        MentionsList = [];
        if (widget.type != null) {
          BlocProvider.of<AddPostBloc>(context).add(Emit1());
          if (widget.type == MediaTypes.reel) {
            if (isAdd) {
              String combinedPaths = widget.pickedFile!.path;
              String CompinedTags =
                  Tags.map((tag) => jsonEncode(tag.toJson())).join(',');
              String CompinedMentions =
                  Mentions.map((mention) => jsonEncode(mention.toJson()))
                      .join(',');
if(Platform.isIOS) {
  await startForegroundTask(
      _receivePort,
      caption,
      MediaTypes.reel,
      combinedPaths,
      CompinedMentions,
      CompinedTags,
      widget.duration!.inSeconds.toString());
}
if(Platform.isAndroid) {
  await Workmanager()
      .registerOneOffTask('addReel', 'addReel', inputData: {
    'caption': caption,
    'pickedFiles': combinedPaths,
    'tags': CompinedTags,
    'mentions': CompinedMentions,
    'mediaType': MediaTypes.reel,
    'duration': widget.duration!.inSeconds.toString()
  });
}
              // salek
              Navigator.pop(context);

              Future.delayed(const Duration(milliseconds: 5000), () {
                Navigator.pop(context);
              });

              Navigator.pop(context);

              // Navigator.pop(context);
              // Navigator.pop(context);
              // Navigator.pop(context);
              /* widget.bloc2!.add(
                CreateReelE(context, widget.pickedFile!, caption, Tags,
                    Mentions, widget.type!, widget.duration),
              );*/
            } else {
              widget.bloc3!.add(
                UpdateReelEvent(
                    context, widget.currentMedia!.id!, caption, Tags, Mentions),
              );
            }
          } else if (widget.type == MediaTypes.story) {
            String combinedPaths = widget.pickedFile!.path;
            String CompinedTags =
                Tags.map((tag) => jsonEncode(tag.toJson())).join(',');
            String CompinedMentions =
                Mentions.map((mention) => jsonEncode(mention.toJson()))
                    .join(',');
  if (Platform.isIOS) {
    await startForegroundTask(
        _receivePort,
        caption,
        MediaTypes.story,
        combinedPaths,
        CompinedMentions,
        CompinedTags,
        widget.duration!.inSeconds.toString());
  }
            if (Platform.isAndroid) {
              await Workmanager()
                  .registerOneOffTask('addReel', 'addReel', inputData: {
                'caption': caption,
                'pickedFiles': combinedPaths,
                'tags': CompinedTags,
                'mentions': CompinedMentions,
                'mediaType': MediaTypes.story,
                'duration': widget.duration!.inSeconds.toString()
              });
            }
            // salek
            Navigator.pop(context);

            Future.delayed(const Duration(milliseconds: 5000), () {
              Navigator.pop(context);
            });

            Navigator.pop(context);

            // Navigator.pop(context);
            // Navigator.pop(context);
            // Navigator.pop(context);
            /*widget.bloc2!.add(
              CreateStoryE(context, widget.pickedFile!, caption, Tags, Mentions,
                  widget.type!, widget.duration),
            );*/
          }
        } else if (isAdd) {
          String combinedPaths =
              pickedFiles.map((file) => file.path).join('**,**');
          String CompinedTags =
              Tags.map((tag) => jsonEncode(tag.toJson())).join(',');
          String CompinedMentions =
              Mentions.map((mention) => jsonEncode(mention.toJson())).join(',');
if(Platform.isIOS) {
  await startForegroundTask(
      _receivePort,
      caption,
      MediaTypes.post,
      combinedPaths,
      CompinedMentions,
      CompinedTags,
      '');
}
         if(Platform.isAndroid) {
           await Workmanager()
               .registerOneOffTask('addReel', 'addReel', inputData: {
             'caption': caption,
             'pickedFiles': combinedPaths,
             'tags': CompinedTags,
             'mentions': CompinedMentions,
             'mediaType': MediaTypes.post
           });
         }
          Navigator.pop(context);
          /*
          BlocProvider.of<AddPostBloc>(context).add(
            AddPostE(
                context, pickedFiles, caption, MediaTypes.post, Tags, Mentions),
          );
          */
        } else {
          BlocProvider.of<AddPostBloc>(context).add(Emit1());
          widget.bloc1!.add(
            UpdatePostEvent(
                context, widget.currentMedia!.id!, caption, Tags, Mentions),
          );
        }
      },
    );
  }

  AnimatedContainer mentionListWidget(
      BuildContext context, HomeStates state, AddPostState state1) {
    return AnimatedContainer(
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
      child: state1.mentionsListLoading && state1.mentionsList.length == 0
          ? Center(
              child: CircularProgressIndicator(
                color: AppColors.font,
              ),
            )
          : GestureDetector(
              onVerticalDragDown: (details) {},
              child: ListView.separated(
                controller: mentionListController,
                //physics: BouncingScrollPhysics(),
                padding: EdgeInsets.only(top: 5),
                itemBuilder: (context, index) {
                  if (index == state1.mentionsList.length) {
                    return InkWell(
                      onTap: () {
                        if (state1.mentionsListPagination != null &&
                            state1.mentionsListPagination!.next_page != null) {
                          print(
                              "###########################1111111111######################");
                          BlocProvider.of<AddPostBloc>(context)
                              .add(GetMentionsList(
                            context,
                            state1.mentionsListPagination!.next_page!,
                            state.currentKey
                                .replaceAll('@', '')
                                .split('_')
                                .last
                                .trim(),
                          ));
                        }
                      },
                      child: Center(
                        child: Container(
                          height: 40,
                          width: 40,
                          margin: EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.all(
                              Radius.circular(20),
                            ),
                            color: AppColors.secondColor.withOpacity(0.3),
                            boxShadow: [
                              BoxShadow(
                                color: AppColors.blackColor.withOpacity(0.05),
                                blurRadius: 2,
                                spreadRadius: 1.5,
                                offset: Offset(0, 2),
                              )
                            ],
                          ),
                          child: Icon(
                            Icons.refresh,
                            color: AppColors.secondColor,
                          ),
                        ),
                      ),
                    );
                  } else {
                    return mentionListItem(state1, index, state, context);
                  }
                },
                separatorBuilder: (context, index) {
                  return Divider(
                    height: 3,
                  );
                },
                itemCount: state1.mentionsListPagination != null &&
                        state1.mentionsListPagination!.next_page != null
                    ? state1.mentionsList.length + 1
                    : state1.mentionsList.length,
              ),
            ),
    );
  }

  InkWell mentionListItem(
      AddPostState state1, int index, HomeStates state, BuildContext context) {
    return InkWell(
      onTap: () {
        String name = state1.mentionsList[index].name!.replaceAll(' ', '_');
        String key = state.currentKey;
        if (widget.PostContentController.text.lastIndexOf('@') - 1 < 0 ||
            widget.PostContentController.text[
                    widget.PostContentController.text.lastIndexOf('@') - 1] ==
                "\n" ||
            widget.PostContentController.text[
                    widget.PostContentController.text.lastIndexOf('@') - 1] ==
                " ") {
          widget.PostContentController.text = widget.PostContentController.text
                  .replaceFirst(key, "@${name} ",
                      widget.PostContentController.text.lastIndexOf('@'))
                  .trim() +
              " ";
        } else {
          widget.PostContentController.text = widget.PostContentController.text
                  .replaceFirst(key, " @${name} ",
                      widget.PostContentController.text.lastIndexOf('@'))
                  .trim() +
              " ";
        }

        textCurrentLength = widget.PostContentController.text.length;
        widget.PostContentController.selection = TextSelection.fromPosition(
            TextPosition(offset: widget.PostContentController.text.length));
        MentionsList.add(MentionModel(
          id: state1.mentionsList[index].id.toString(),
          source_text: "@${name}",
        ));
        state.AtSignUsersListHeight = 0;
        state.AtSignUsersListTopPostion = 148;
        state.currentKey = "";
        start = false;
        context.read<HomeBlocs>().add(Emit());
      },
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: 10,
          vertical: 6,
        ),
        child: Text(
          state1.mentionsList[index].name ?? '',
          style: TextStyle(
            color: AppColors.blackColor,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
