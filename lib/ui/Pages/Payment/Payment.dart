import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Payment/bloc/payment_event.dart';
import 'package:hashi/ui/Pages/Payment/stripe_payment/PaymentManager.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

import 'bloc/payment_bloc.dart';
import 'bloc/payment_state.dart';

// ignore: must_be_immutable
class Payment extends StatefulWidget {
  PaymentArguments arguments;
  Payment({super.key, required this.arguments});

  @override
  State<Payment> createState() => _PaymentState();
}

class _PaymentState extends State<Payment> {
  TextEditingController? controllerCardName =
      new TextEditingController(text: "");
  TextEditingController? controllerCardNum =
      new TextEditingController(text: "");
  TextEditingController? controllerExp = new TextEditingController(text: "");
  TextEditingController? controllerCvv = new TextEditingController(text: "");
  int selectedBank = 0;
  @override
  Widget build(BuildContext context) {
    bool isArabic = LocalStorageService().language == 'ar';
    return Scaffold(
      appBar: AppBar(
        leadingWidth: 80,
        leading: IconButton(
          onPressed: () {
            Navigator.of(context).pop();
          },
          icon: SvgIcon(
            isArabic ? SvgIcons.arrowRight : SvgIcons.arrowLeft,
            size: 34,
          ),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              physics: BouncingScrollPhysics(),
              padding: EdgeInsets.symmetric(horizontal: 24),
              children: [
                Text(
                  getLang(context, LangKey.Payment),
                  style: TextStyle(fontSize: 30, fontWeight: FontWeight.w700),
                ),
                Text(
                  getLang(context, LangKey.PleaseSelectPaymentMethod),
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w400),
                ),
                SizedBox(
                  height: 24,
                ),
                InkWell(
                  onTap: () {
                    PaymentManager.makePayment(context);
                    // showModalBottomSheet(
                    //   isScrollControlled: true,
                    //   useSafeArea: true,
                    //   shape: RoundedRectangleBorder(
                    //     borderRadius: BorderRadius.only(
                    //       topLeft: Radius.circular(10),
                    //       topRight: Radius.circular(10),
                    //     ),
                    //   ),
                    //   clipBehavior: Clip.hardEdge,
                    //   context: context,
                    //   builder: (context1) {
                    //     return Container(
                    //       clipBehavior: Clip.hardEdge,
                    //       padding: EdgeInsets.only(
                    //           right: 5,
                    //           left: 5,
                    //           bottom: MediaQuery.of(context).viewInsets.bottom),
                    //       decoration: BoxDecoration(
                    //         borderRadius: BorderRadius.horizontal(
                    //             left: Radius.circular(3),
                    //             right: Radius.circular(3)),
                    //       ),
                    //       child: ListView(
                    //         shrinkWrap: true,
                    //         physics: BouncingScrollPhysics(),
                    //         padding: EdgeInsets.all(24),
                    //         children: [
                    //           ButomModelSheetHeader(context,
                    //               getLang(context, LangKey.CreditCard)),
                    //           SizedBox(
                    //             height: 24,
                    //           ),
                    //           CustomTextFormField(
                    //               controller: controllerCardName,
                    //               labelText:
                    //                   getLang(context, LangKey.CardHolderName),
                    //               validatorFun: null),
                    //           SizedBox(
                    //             height: 14,
                    //           ),
                    //           CustomTextFormField(
                    //               controller: controllerCardNum,
                    //               labelText:
                    //                   getLang(context, LangKey.CardNumber),
                    //               validatorFun: null),
                    //           SizedBox(
                    //             height: 14,
                    //           ),
                    //           Row(
                    //             children: [
                    //               Expanded(
                    //                 child: CustomTextFormField(
                    //                     controller: controllerExp,
                    //                     labelText: getLang(
                    //                         context, LangKey.ExpiryDate),
                    //                     validatorFun: null),
                    //               ),
                    //               SizedBox(
                    //                 width: 14,
                    //               ),
                    //               Expanded(
                    //                 child: CustomTextFormField(
                    //                     controller: controllerCvv,
                    //                     labelText:
                    //                         getLang(context, LangKey.CVV),
                    //                     validatorFun: null),
                    //               )
                    //             ],
                    //           ),
                    //           SizedBox(
                    //             height: 24,
                    //           ),
                    //           CustomeElevatedButton(
                    //             text: getLang(context, LangKey.ConfirmPayment),
                    //             onPressedFun: () {
                    //               Navigator.pop(context);
                    //               showModalBottomSheet(
                    //                 context: context,
                    //                 shape: RoundedRectangleBorder(
                    //                   borderRadius: BorderRadius.only(
                    //                     topLeft: Radius.circular(10),
                    //                     topRight: Radius.circular(10),
                    //                   ),
                    //                 ),
                    //                 clipBehavior: Clip.hardEdge,
                    //                 builder: (context) {
                    //                   return Container(
                    //                     clipBehavior: Clip.hardEdge,
                    //                     padding:
                    //                         EdgeInsets.symmetric(horizontal: 5),
                    //                     height: 370,
                    //                     decoration: BoxDecoration(
                    //                       borderRadius: BorderRadius.horizontal(
                    //                         left: Radius.circular(3),
                    //                         right: Radius.circular(3),
                    //                       ),
                    //                     ),
                    //                     child: ListView(
                    //                       physics: BouncingScrollPhysics(),
                    //                       padding: EdgeInsets.all(30),
                    //                       children: [
                    //                         Center(
                    //                           child: Container(
                    //                             margin:
                    //                                 EdgeInsets.only(bottom: 14),
                    //                             height: 60,
                    //                             width: 60,
                    //                             child: Image.asset(
                    //                               Assets.checkOk,
                    //                             ),
                    //                           ),
                    //                         ),
                    //                         Center(
                    //                           child: Text(
                    //                             getLang(
                    //                                 context, LangKey.Success),
                    //                             style: TextStyle(
                    //                               fontSize: 30,
                    //                               fontFamily: AppFonts.OpenSans,
                    //                               fontWeight: FontWeight.w700,
                    //                             ),
                    //                           ),
                    //                         ),
                    //                         Center(
                    //                           child: Text(
                    //                             '${getLang(context, LangKey.ReceiptId)}: #342345325434',
                    //                             style: TextStyle(
                    //                               fontSize: 18,
                    //                               fontFamily: AppFonts.OpenSans,
                    //                               fontWeight: FontWeight.w400,
                    //                             ),
                    //                           ),
                    //                         ),
                    //                         SizedBox(
                    //                           height: 8,
                    //                         ),
                    //                         Center(
                    //                           child: Text(
                    //                             getLang(
                    //                                 context,
                    //                                 LangKey
                    //                                     .WireTransferMayTakesUpTo),
                    //                             textAlign: TextAlign.center,
                    //                             style: TextStyle(
                    //                               fontSize: 18,
                    //                               color: AppColors.lightGrey,
                    //                               fontFamily: AppFonts.OpenSans,
                    //                               fontWeight: FontWeight.w400,
                    //                             ),
                    //                           ),
                    //                         ),
                    //                         SizedBox(
                    //                           height: 40,
                    //                         ),
                    //                         CustomeElevatedButton(
                    //                           text: getLang(context,
                    //                               LangKey.ConfirmPayment),
                    //                           onPressedFun: () {
                    //                             LocalStorageService()
                    //                                     .loginType =
                    //                                 AppLoginType.Business;
                    //                             AppLoginType.type =
                    //                                 AppLoginType.Business;
                    //                             Navigator.pushNamed(
                    //                                 context, Routes.mainPage);
                    //                           },
                    //                         )
                    //                       ],
                    //                     ),
                    //                   );
                    //                 },
                    //               );
                    //             },
                    //           )
                    //         ],
                    //       ),
                    //     );
                    //   },
                    // );
                  },
                  child: Container(
                    height: 50,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                        border:
                            Border.all(color: AppColors.lightGrey, width: 0),
                        borderRadius: BorderRadius.circular(3)),
                    child: Row(
                      children: [
                        Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 15, right: 10),
                              height: 24,
                              width: 24,
                              child: Image.asset(
                                Assets.creditCard,
                              ),
                            ),
                            Text(
                              getLang(context, LangKey.CreditCard),
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w400),
                            )
                          ],
                        ),
                        Spacer(),
                        SvgIcon(
                          isArabic ? SvgIcons.arrowLeft : SvgIcons.arrowRight,
                          size: 24,
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 14,
                ),
                InkWell(
                  onTap: () {
                    showModalBottomSheet(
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
                      builder: (context) {
                        return BlocProvider(
                          create: (context) =>
                              PaymentBloc()..add(getBanks(context)),
                          child: StatefulBuilder(
                            builder:
                                (BuildContext context, StateSetter setState) {
                              return Container(
                                clipBehavior: Clip.hardEdge,
                                padding: EdgeInsets.symmetric(horizontal: 5),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.horizontal(
                                      left: Radius.circular(3),
                                      right: Radius.circular(3)),
                                ),
                                child: ListView(
                                  shrinkWrap: true,
                                  physics: BouncingScrollPhysics(),
                                  padding: EdgeInsets.all(24),
                                  children: [
                                    ButomModelSheetHeader(context,
                                        getLang(context, LangKey.BankTransfer)),
                                    BlocBuilder<PaymentBloc, PaymentState>(
                                      builder: (context, state) {
                                        if (state.currentState ==
                                            StateEnum.loading)
                                          return Center(
                                            child: CircularProgressIndicator(
                                              color: AppColors.font,
                                            ),
                                          );
                                        else
                                          return ListView.separated(
                                            physics: BouncingScrollPhysics(),
                                            padding: EdgeInsets.only(top: 24),
                                            shrinkWrap: true,
                                            itemCount: state.Banks.length,
                                            itemBuilder: (context, index) {
                                              return InkWell(
                                                onTap: () {
                                                  setState(() {
                                                    selectedBank = index;
                                                  });
                                                },
                                                child: Container(
                                                  height: 50,
                                                  clipBehavior: Clip.hardEdge,
                                                  decoration: BoxDecoration(
                                                    border: Border.all(
                                                        color:
                                                            AppColors.lightGrey,
                                                        width: 0),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            3),
                                                  ),
                                                  child: Row(
                                                    children: [
                                                      Container(
                                                        height: 17,
                                                        width: 82,
                                                        padding:
                                                            EdgeInsets.only(
                                                                right: 10,
                                                                left: 10),
                                                        child:
                                                            CachedNetworkImage(
                                                                imageUrl: state
                                                                    .Banks[
                                                                        index]
                                                                    .image!),
                                                      ),
                                                      Spacer(),
                                                      Radio(
                                                        activeColor: AppColors
                                                            .secondColor,
                                                        value: selectedBank ==
                                                            index,
                                                        groupValue: true,
                                                        onChanged: ((value) {
                                                          setState(() {
                                                            selectedBank =
                                                                index;
                                                          });
                                                        }),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              );
                                            },
                                            separatorBuilder: (context, i) {
                                              return SizedBox(
                                                height: 14,
                                              );
                                            },
                                          );
                                      },
                                    ),
                                    SizedBox(
                                      height: 24,
                                    ),
                                    BlocBuilder<PaymentBloc, PaymentState>(
                                      builder: (context, state) {
                                        return Visibility(
                                          visible: state.currentState ==
                                              StateEnum.Success,
                                          child: CustomeElevatedButton(
                                            text: getLang(
                                                context, LangKey.Confirm),
                                            onPressedFun: () {
                                              Navigator.pushNamed(
                                                  context, Routes.bankInfo,
                                                  arguments: BankArguments(
                                                      package: widget
                                                          .arguments.package,
                                                      bank: state.Banks[
                                                          selectedBank]));
                                            },
                                          ),
                                        );
                                      },
                                    )
                                  ],
                                ),
                              );
                            },
                          ),
                        );
                      },
                    );
                  },
                  child: Container(
                    height: 50,
                    clipBehavior: Clip.hardEdge,
                    decoration: BoxDecoration(
                        border:
                            Border.all(color: AppColors.lightGrey, width: 0),
                        borderRadius: BorderRadius.circular(3)),
                    child: Row(
                      children: [
                        Row(
                          children: [
                            Container(
                              margin: EdgeInsets.only(left: 15, right: 10),
                              height: 24,
                              width: 24,
                              child: Image.asset(
                                Assets.bank,
                              ),
                            ),
                            Text(
                              getLang(context, LangKey.BankTransfer),
                              style: TextStyle(
                                  fontSize: 14, fontWeight: FontWeight.w400),
                            )
                          ],
                        ),
                        Spacer(),
                        SvgIcon(
                          isArabic ? SvgIcons.arrowLeft : SvgIcons.arrowRight,
                          size: 24,
                        )
                      ],
                    ),
                  ),
                ),
                SizedBox(
                  height: 32,
                ),
              ],
            ),
          ),
          Spacer(),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding:
                      const EdgeInsets.only(left: 24, right: 24, bottom: 24),
                  child: CustomeElevatedButton(
                      text: getLang(context, LangKey.Next),
                      onPressedFun: () {
                        //Navigator.pushNamed(context, Routes.PaymentExtra);
                      }),
                ),
              ),
            ],
          )
        ],
      ),
    );
  }
}
