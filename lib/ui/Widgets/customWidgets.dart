import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/duration.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Notification/model/notification_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:url_launcher/url_launcher.dart';

Row ButomModelSheetHeader(BuildContext context, String titel) {
  return Row(
    children: [
      Text(
        titel,
        style: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
      Spacer(),
      InkWell(
        onTap: () {
          Navigator.pop(context);
        },
        child: SvgIcon(
          SvgIcons.closeBtn,
          size: 24,
        ),
      )
    ],
  );
}

Widget Feature(String value) {
  return Padding(
    padding: const EdgeInsets.only(top: 3),
    child: Row(
      children: [
        Icon(
          Icons.check,
          color: AppColors.blackColor,
          size: 14,
        ),
        Text(
          value,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w400),
        ),
      ],
    ),
  );
}

Widget NoSearchResult(String value) {
  return Container(
    height: 130,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.all(
        Radius.circular(10),
      ),
      color: AppColors.whiteColor,
      boxShadow: [
        BoxShadow(
          color: AppColors.blackColor.withOpacity(0.1),
          blurRadius: 4,
          spreadRadius: 0.1,
          offset: Offset(0, 0),
        )
      ],
    ),
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Image.asset(
          Assets.noSearchResult,
          height: 85,
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    ),
  );
}

Widget SettingButton(String icon, String name, bool isArabic,
    {bool whithValue = false, String value = "", bool loading = false}) {
  return Container(
    height: 35,
    child: Row(
      children: [
        SvgIcon(
          icon,
          size: 20,
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Text(
            name,
            style: TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 14,
            ),
          ),
        ),
        Spacer(),
        if (whithValue)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Text(
              value,
              style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                  color: AppColors.font),
            ),
          ),
        loading
            ? Padding(
                padding: const EdgeInsets.all(4),
                child: SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    color: AppColors.blackColor,
                    strokeWidth: 2,
                  ),
                ),
              )
            : SvgIcon(
                isArabic ? SvgIcons.arrowLeft : SvgIcons.arrowRight,
                size: 24,
              ),
      ],
    ),
  );
}

Widget SettingSubPageHeader(BuildContext context, String titel,
    {double fontSize = 16, double padding = 0}) {
  bool isArabic = LocalStorageService().language == 'ar';
  return InkWell(
    onTap: () {
      Navigator.of(context).pop();
    },
    child: Container(
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.all(
          Radius.circular(5),
        ),
        color: AppColors.whiteColor,
        boxShadow: [
          BoxShadow(
            color: AppColors.blackColor.withOpacity(0.1),
            blurRadius: 4,
            spreadRadius: 0.1,
            offset: Offset(0, 0),
          )
        ],
      ),
      child: Row(
        children: [
          Stack(
            children: [
              AnimatedContainer(
                padding: EdgeInsets.only(right: padding),
                duration: Duration(milliseconds: 300),
                child: Padding(
                  padding: const EdgeInsets.all(9.0),
                  child: SvgIcon(
                    isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
                    size: 34,
                  ),
                ),
              ),
              Padding(
                padding:
                    const EdgeInsets.symmetric(vertical: 12, horizontal: 50),
                child: AnimatedDefaultTextStyle(
                  duration: Duration(milliseconds: 300),
                  style: TextStyle(
                    fontSize: fontSize,
                    color: AppColors.blackColor,
                    fontWeight: FontWeight.w600,
                  ),
                  child: Text(
                    titel,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}

Widget NotificationPageHeader(BuildContext context, String titel,
    {double fontSize = 16, double padding = 0}) {
  bool isArabic = LocalStorageService().language == 'ar';
  return Container(
    height: 50,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.all(
        Radius.circular(5),
      ),
      color: AppColors.whiteColor,
      boxShadow: [
        BoxShadow(
          color: AppColors.blackColor.withOpacity(0.1),
          blurRadius: 4,
          spreadRadius: 0.1,
          offset: Offset(0, 0),
        )
      ],
    ),
    child: Row(
      children: [
        Stack(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              child: AnimatedDefaultTextStyle(
                duration: Duration(milliseconds: 300),
                style: TextStyle(
                  fontSize: fontSize,
                  color: AppColors.blackColor,
                  fontWeight: FontWeight.w600,
                ),
                child: Text(
                  titel,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget OldReceiptDetails(context, PaymentInfoModel? payment) {
  return Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.all(
        Radius.circular(10),
      ),
      color: AppColors.whiteColor,
      boxShadow: [
        BoxShadow(
          color: AppColors.blackColor.withOpacity(0.1),
          blurRadius: 4,
          spreadRadius: 0.1,
          offset: Offset(0, 0),
        )
      ],
    ),
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getLang(context, LangKey.ReceiptId),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
              ),
            ),
            Text(
              payment!.code!,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(
              height: 14,
            ),
            Text(
              getLang(context, LangKey.Status),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
              ),
            ),
            Text(
              (payment.sys_status == "PENDING_REVIEW")
                  ? getLang(context,
                      LangKey.PendingReview) // if part of Flutter if else
                  : getLang(context, LangKey.paid),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getLang(context, LangKey.Date),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
              ),
            ),
            Text(
              payment.created_at.toString(),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(
              height: 14,
            ),
            Text(
              getLang(context, LangKey.PaymentMethod),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
              ),
            ),
            Text(
              (payment.method == "bank_transfer")
                  ? getLang(context,
                      LangKey.BankTransfer) // if part of Flutter if else
                  : getLang(context, LangKey.CreditCard),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              getLang(context, LangKey.Price),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
              ),
            ),
            Text(
              "${payment.package_price} ${payment.currency_code}",
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            SizedBox(
              height: 14,
            ),
            Text(
              getLang(context, LangKey.Invoice),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: AppColors.darkGrey,
              ),
            ),
            InkWell(
              onTap: () async {
                final _url = Uri.parse(payment.transaction_invoice_url ?? "");
                if (!await launchUrl(_url,
                    mode: LaunchMode.externalApplication)) {
                  // <--
                  throw Exception('Could not launch $_url');
                }
              },
              child: Text(
                getLang(context, LangKey.ClickHere),
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.font,
                  decoration: TextDecoration.underline,
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

Widget NotificationWidget(int type, NotificationModel notification) {
  bool isArabic = LocalStorageService().language == 'ar';
  return Container(
    height: 85,
    padding: EdgeInsets.only(left: isArabic ? 0 : 14, right: isArabic ? 14 : 0),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.all(
        Radius.circular(10),
      ),
      color: AppColors.whiteColor,
      boxShadow: [
        BoxShadow(
          color: AppColors.blackColor.withOpacity(0.1),
          blurRadius: 4,
          spreadRadius: 0.1,
          offset: Offset(0, 0),
        )
      ],
    ),
    child: Row(
      children: [
        Container(
          width: 60,
          height: 60,
          clipBehavior: Clip.hardEdge,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(60),
            color: AppColors.whiteColor,
          ),
          child: CircleAvatar(
            backgroundColor: AppColors.homeBackGround,
            child: SizedBox(
              height: 60,
              width: 60,
              child: CircleAvatar(
                  backgroundColor: AppColors.font.withOpacity(0.1),
                  child: CachedNetworkImage(
                    imageUrl: notification.icon!,
                    errorWidget: (context, url, error) {
                      return Container();
                    },
                    fit: BoxFit.fill,
                  )
                  /*  Image.asset(
                  Assets.company,
                  fit: BoxFit.fill,
                ),*/
                  ),
            ),
          ),
        ),
        SizedBox(
          width: 10,
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                notification.title ?? '',
                //'Notification title must be here',
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.max,
                children: [
                  Text(
                    notification.body ?? '',
                    style: TextStyle(
                        fontWeight: FontWeight.w400,
                        fontSize: 12,
                        color: AppColors.darkGrey,
                        overflow: TextOverflow.ellipsis),
                    maxLines: 2,
                  ),
                ],
              ),
              Text(
                durationWord.getDurationWord(notification.duration),
                style: TextStyle(
                  fontWeight: FontWeight.w400,
                  fontSize: 12,
                ),
              )
            ],
          ),
        ),
        //Spacer(),
        Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            type == 1
                ? Padding(
                    padding: EdgeInsets.only(
                        right: isArabic ? 0 : 14, left: isArabic ? 14 : 0),
                    child: Container(
                      height: 10,
                      width: 10,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.all(
                          Radius.circular(5),
                        ),
                        color: AppColors.font,
                      ),
                    ),
                  )
                : type == 2
                    ? Container(
                        height: 85,
                        width: 6,
                        decoration: BoxDecoration(
                          borderRadius: isArabic
                              ? BorderRadius.only(
                                  topLeft: Radius.circular(10),
                                  bottomLeft: Radius.circular(10),
                                )
                              : BorderRadius.only(
                                  topRight: Radius.circular(10),
                                  bottomRight: Radius.circular(10),
                                ),
                          color: AppColors.font,
                        ),
                      )
                    : SizedBox()
          ],
        )
      ],
    ),
  );
}

Future<dynamic> showErrorDialog(BuildContext context, String title,
    ErrorsInvalidFieldsModel invalidFields) {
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
                Text(
                  getLang(context, LangKey.SomethingWentWrong),
                  style: TextStyle(
                      fontSize: 20,
                      color: AppColors.redColor,
                      fontWeight: FontWeight.w700),
                ),
                SizedBox(
                  height: 5,
                ),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      fontSize: 14,
                      color: AppColors.blackColor,
                      fontWeight: FontWeight.w500),
                ),
                SizedBox(
                  height: 24,
                ),
                SizedBox(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemBuilder: (context, index) {
                      return Row(
                        children: [
                          Expanded(
                            child: Text(
                              (invalidFields.invalid_fields[index].field ??
                                      '') +
                                  " : " +
                                  (invalidFields
                                          .invalid_fields[index].message ??
                                      ''),
                              //textAlign: TextAlign.center,
                              style: TextStyle(
                                  fontSize: 14, color: AppColors.Grey),
                            ),
                          ),
                        ],
                      );
                    },
                    itemCount: invalidFields.invalid_fields.length,
                    separatorBuilder: (BuildContext context, int index) {
                      return Divider();
                    },
                  ),
                ),
                if (invalidFields.message != null)
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          (invalidFields.message ?? ''),
                          //textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 14, color: AppColors.Grey),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ],
        );
      });
}

List<String> ContentProccess(String content) {
  //content ='''Lorem Ipsum is @farouk_almoudarres simply dummy text of the printing and typesetting industry.\nLorem Ipsum has been the industry1.\n2Lorem Ipsum is @farouk_almoudarres simply dummy\ntext of the printing and typesetting industry.\nLorem Ipsum has been the industry\nLorem Ipsum is @farouk_almoudarres simply dummy\ntext of the printing and typesetting industry.\nLorem Ipsum has been the industry''';
  String firstHalf = "";
  String secondHalf = "";
  List<String> lines = content.split('\n');
  int secondHalfStartFrom = 0;
  for (var i = 0; i < lines.length; i++) {
    if (i == 3) break;
    if (i != 0 && firstHalf.length + lines[i].length > 130) break;
    if (i == 0 && firstHalf.length + lines[i].length > 130) {
      firstHalf = content.substring(0, 130);
      secondHalf = content.substring(130, content.length);
      break;
    }
    if (i != 0) firstHalf += '\n';
    firstHalf += lines[i];
    secondHalfStartFrom = i + 1;
  }
  if (secondHalf == "") {
    for (var i = secondHalfStartFrom; i < lines.length; i++) {
      secondHalf += '\n' + lines[i];
    }
  }
  return [firstHalf, secondHalf];
}
