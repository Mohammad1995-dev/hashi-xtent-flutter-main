import 'package:flutter/material.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

// ignore: must_be_immutable
class Subscriptions extends StatefulWidget {
  SubscriptionArguments arguments;
  Subscriptions({super.key, required this.arguments});

  @override
  State<Subscriptions> createState() => _SubscriptionsState();
}

class _SubscriptionsState extends State<Subscriptions> {
  TextEditingController? oldPasswordController =
      new TextEditingController(text: "");
  TextEditingController? newPasswordController =
      new TextEditingController(text: "");
  TextEditingController? reTypePasswordController =
      new TextEditingController(text: "");
  double animateHeight = 310;
  double size = 10;
  double? padding;
  List<PaymentInfoModel>? payments;

  @override
  void initState() {
    Future.delayed(
      const Duration(milliseconds: 40),
      () {
        setState(() {
          animateHeight = 0;
          size = 16;
          padding = 0;
        });
      },
    );
    payments = widget.arguments.payments;
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

    bool isArabic = LocalStorageService().language == 'ar';
    padding = padding ?? MediaQuery.of(context).size.width - 80;
    return Scaffold(
      body: Stack(
        children: [
          ListView(
            padding: EdgeInsets.symmetric(horizontal: 14),
            physics: BouncingScrollPhysics(),
            children: [
              SizedBox(
                height: 135,
              ),
              widget.arguments.subscription == null
                  ? Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                            width: 180,
                            child: Image.asset(Assets.newsFeedIsEmpty)),
                        Text(
                          getLang(context, LangKey.PackageInfoIsEmpty),
                          style: TextStyle(
                              fontSize: 20, fontWeight: FontWeight.w600),
                        ),
                      ],
                    )
                  : Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          child: Row(
                            children: [
                              Text(
                                getTrans(LangKey.CurrentPackage),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              Spacer(),
                              Text(
                                "${widget.arguments.subscription!.days_left} ${getTrans(LangKey.DaysRemmaining)}",
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.font,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          height: 182,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(
                              color: AppColors.lightGrey,
                            ),
                          ),
                          child: Stack(
                            children: [
                              Positioned(
                                left: isArabic ? 24 : null,
                                right: isArabic ? null : 24,
                                bottom: 24,
                                height: 75,
                                child: Column(
                                  children: [
                                    Text(
                                      widget.arguments.subscription!.payment!
                                          .package!.price
                                          .toString(),
                                      style: TextStyle(
                                        color: AppColors.font,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      "USD",
                                      style: TextStyle(
                                        color: AppColors.font,
                                        fontSize: 24,
                                        fontWeight: FontWeight.w400,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Positioned(
                                right: isArabic ? 24 : null,
                                left: isArabic ? null : 24,
                                top: 24,
                                height: 182,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.arguments.subscription!.payment!
                                          .package!.title
                                          .toString(),
                                      style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    SizedBox(
                                      height: isArabic ? 10 : 12,
                                    ),
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceEvenly,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: List.generate(
                                        widget.arguments.subscription!.payment!
                                            .package!.arr!.length,
                                        (i) => Feature(widget
                                            .arguments
                                            .subscription!
                                            .payment!
                                            .package!
                                            .arr![i]),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
              payments == null || payments!.length == 0
                  ? SizedBox()
                  : Padding(
                      padding: const EdgeInsets.only(top: 24, bottom: 14),
                      child: Row(
                        children: [
                          Text(
                            getTrans(LangKey.OrdersList),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
              payments == null
                  ? Center(
                      child: CircularProgressIndicator(
                        color: AppColors.font,
                      ),
                    )
                  : ListView.separated(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      padding: EdgeInsets.only(bottom: 20),
                      itemBuilder: (context, index) {
                        return OldReceiptDetails(context, payments![index]);
                      },
                      separatorBuilder: (context, index) {
                        return SizedBox(
                          height: 14,
                        );
                      },
                      itemCount: payments!.length,
                    ),
              if (widget.arguments.subscription == null &&
                  payments!
                      .where(
                          (element) => element.sys_status == "PENDING_REVIEW")
                      .isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Expanded(
                        child: CustomeElevatedButton(
                          text: getTrans(LangKey.Renew),
                          onPressedFun: () {
                            Navigator.pushNamed(context, Routes.subscribePage);
                          },
                        ),
                      )
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(
            height: 133,
            child: Container(
              color: AppColors.homeBackGround,
              child: Column(
                children: [
                  SizedBox(
                    height: 55,
                  ),
                  AnimatedContainer(
                    duration: Duration(milliseconds: 300),
                    height: animateHeight,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: SettingSubPageHeader(
                        context, getTrans(LangKey.Subscriptions),
                        fontSize: size, padding: padding ?? 0),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
