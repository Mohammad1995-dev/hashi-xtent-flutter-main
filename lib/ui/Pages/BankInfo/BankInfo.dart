import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Payment/model/CreatePayment_body_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/UploadReceipt_body_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/BankInfo/bloc/BankInfo_blocs.dart';
import 'package:hashi/ui/Pages/BankInfo/bloc/BankInfo_states.dart';
import 'package:hashi/ui/Widgets/customTextFormField.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';
import 'package:path/path.dart';
import 'bloc/BankInfo_events.dart';

// ignore: must_be_immutable
class BankInfo extends StatefulWidget {
  BankArguments arguments;
  BankInfo({super.key, required this.arguments});

  @override
  State<BankInfo> createState() => _BankInfoState();
}

class _BankInfoState extends State<BankInfo> {
  late final BankInfoBlocs _bloc;
  @override
  void initState() {
    _bloc = BankInfoBlocs();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    String getTrans(key) {
      return getLang(context, key);
    }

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
      body: BlocProvider.value(
          value: _bloc
            ..add(createPayment(
                PaymentBodyModel(
                    method: 'bank_transfer',
                    bank_id: widget.arguments.bank!.id,
                    package_id: widget.arguments.package!.id),
                context)),
          child: BlocBuilder<BankInfoBlocs, BankInfoStates>(
            builder: (context, state) {
              if (state.currentState == StateEnum.loading) {
                return Center(
                  child: CircularProgressIndicator(
                    color: AppColors.font,
                  ),
                );
              } else
                return Column(
                  children: [
                    Expanded(
                      child: ListView(
                        physics: BouncingScrollPhysics(),
                        padding: EdgeInsets.symmetric(horizontal: 24),
                        children: [
                          Text(
                            getTrans(LangKey.BankInfo),
                            style: TextStyle(
                                fontSize: 30, fontWeight: FontWeight.w700),
                          ),
                          SizedBox(
                            height: 24,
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
                                        widget.arguments.package!.price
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
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.arguments.package!.title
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
                                          widget.arguments.package!.arr!.length,
                                          (i) => Feature(widget
                                              .arguments.package!.arr![i]),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          BlocBuilder<BankInfoBlocs, BankInfoStates>(
                            builder: (context, state) {
                              return Column(
                                children: [
                                  SizedBox(
                                    height: 24,
                                  ),
                                  CustomTextFormField(
                                    controller: state.bankNameController,
                                    labelText: getTrans(LangKey.BankInfo),
                                    isReadOnly: true,
                                    validatorFun: (p0) {
                                      return null;
                                    },
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                              text: state
                                                  .bankNameController!.text),
                                        );

                                        Fluttertoast.showToast(
                                            msg: 'copied to Clipboard');
                                      },
                                      splashColor: AppColors.transparent,
                                      highlightColor: AppColors.transparent,
                                      icon: SvgIcon(
                                        SvgIcons.copy,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  CustomTextFormField(
                                    controller: state.accountNumberController,
                                    labelText: getTrans(LangKey.AccountNumber),
                                    isReadOnly: true,
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                              text: state
                                                  .accountNumberController!
                                                  .text),
                                        );

                                        Fluttertoast.showToast(
                                            msg: 'copied to Clipboard');
                                      },
                                      splashColor: AppColors.transparent,
                                      highlightColor: AppColors.transparent,
                                      icon: SvgIcon(
                                        SvgIcons.copy,
                                        size: 24,
                                      ),
                                    ),
                                    validatorFun: (p0) {
                                      return null;
                                    },
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  CustomTextFormField(
                                    controller:
                                        state.accountHolderNameController,
                                    labelText:
                                        getTrans(LangKey.AccountHolderName),
                                    isReadOnly: true,
                                    validatorFun: (p0) {
                                      return null;
                                    },
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                              text: state
                                                  .accountHolderNameController!
                                                  .text),
                                        );

                                        Fluttertoast.showToast(
                                            msg: 'copied to Clipboard');
                                      },
                                      splashColor: AppColors.transparent,
                                      highlightColor: AppColors.transparent,
                                      icon: SvgIcon(
                                        SvgIcons.copy,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  Visibility(
                                    visible:
                                        state.otherInformationsCpntroller !=
                                                null &&
                                            state.otherInformationsCpntroller!
                                                    .text !=
                                                '',
                                    child: Column(
                                      children: [
                                        CustomTextFormField(
                                          controller:
                                              state.otherInformationsCpntroller,
                                          labelText: getTrans(
                                              LangKey.OtherInformations),
                                          isReadOnly: true,
                                          validatorFun: (p0) {
                                            return null;
                                          },
                                          suffixIcon: IconButton(
                                            onPressed: () {
                                              Clipboard.setData(
                                                ClipboardData(
                                                    text: state
                                                        .otherInformationsCpntroller!
                                                        .text),
                                              );

                                              Fluttertoast.showToast(
                                                  msg: 'copied to Clipboard');
                                            },
                                            splashColor: AppColors.transparent,
                                            highlightColor:
                                                AppColors.transparent,
                                            icon: SvgIcon(
                                              SvgIcons.copy,
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 14,
                                        ),
                                      ],
                                    ),
                                  ),
                                  CustomTextFormField(
                                    controller: state.IBANController,
                                    labelText: getTrans(LangKey.IBAN),
                                    isReadOnly: true,
                                    validatorFun: (p0) {
                                      return null;
                                    },
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                              text: state.IBANController!.text),
                                        );

                                        Fluttertoast.showToast(
                                            msg: 'copied to Clipboard');
                                      },
                                      splashColor: AppColors.transparent,
                                      highlightColor: AppColors.transparent,
                                      icon: SvgIcon(
                                        SvgIcons.copy,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  CustomTextFormField(
                                    controller: state.swiftController,
                                    labelText: getTrans(LangKey.Swift),
                                    isReadOnly: true,
                                    validatorFun: (p0) {
                                      return null;
                                    },
                                    suffixIcon: IconButton(
                                      onPressed: () {
                                        Clipboard.setData(
                                          ClipboardData(
                                              text:
                                                  state.swiftController!.text),
                                        );

                                        Fluttertoast.showToast(
                                            msg: 'copied to Clipboard');
                                      },
                                      splashColor: AppColors.transparent,
                                      highlightColor: AppColors.transparent,
                                      icon: SvgIcon(
                                        SvgIcons.copy,
                                        size: 24,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 14,
                                  ),
                                  Visibility(
                                    visible: state.receiptIdController !=
                                            null &&
                                        state.receiptIdController!.text != '',
                                    child: Column(
                                      children: [
                                        CustomTextFormField(
                                          controller: state.receiptIdController,
                                          labelText:
                                              getTrans(LangKey.ReceiptId),
                                          isReadOnly: true,
                                          validatorFun: (p0) {
                                            return null;
                                          },
                                          suffixIcon: IconButton(
                                            onPressed: () {
                                              Clipboard.setData(
                                                ClipboardData(
                                                    text: state
                                                        .receiptIdController!
                                                        .text),
                                              );

                                              Fluttertoast.showToast(
                                                  msg: 'copied to Clipboard');
                                            },
                                            splashColor: AppColors.transparent,
                                            highlightColor:
                                                AppColors.transparent,
                                            icon: SvgIcon(
                                              SvgIcons.copy,
                                              size: 24,
                                            ),
                                          ),
                                        ),
                                        SizedBox(
                                          height: 14,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                          Text(
                            getTrans(LangKey.Msg1),
                            style: TextStyle(
                              color: AppColors.font,
                              fontSize: 12,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                          SizedBox(
                            height: 14,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    CustomeElevatedButton(
                                      type: 2,
                                      text: state.ReceiptFile == null
                                          ? getTrans(LangKey.UploadReceipt)
                                          : basename(state.ReceiptFile!.path),
                                      fontColor: AppColors.secondColor,
                                      color: AppColors.whiteColor,
                                      onPressedFun: () async {
                                        FilePickerResult? result =
                                            await FilePicker.platform.pickFiles(
                                          type: FileType.any,
                                        );
                                        if (result != null) {
                                          File ReceiptFile =
                                              File(result.files.first.path!);
                                          BlocProvider.of<BankInfoBlocs>(
                                                  context)
                                              .add(GetReceiptFile(ReceiptFile));
                                        }
                                      },
                                    ),
                                    if (state.InvalidFields != null &&
                                        _validate(state, 'invoice') != null)
                                      Text(
                                        _validate(state, 'invoice')!,
                                        style: TextStyle(
                                          color: AppColors.redColorUser,
                                          fontSize: 12,
                                          fontWeight: FontWeight.w400,
                                        ),
                                      ),
                                  ],
                                ),
                              )
                            ],
                          ),
                          SizedBox(
                            height: 14,
                          ),
                          Row(
                            children: [
                              Expanded(
                                child: CustomeElevatedButton(
                                  child: state.UploadReceiptState ==
                                          StateEnum.loading
                                      ? SizedBox(
                                          height: 25,
                                          width: 25,
                                          child: CircularProgressIndicator(
                                            color: AppColors.whiteColor,
                                            strokeWidth: 2,
                                          ),
                                        )
                                      : null,
                                  type: 3,
                                  text: getTrans(LangKey.Submit),
                                  onPressedFun: () {
                                    UploadReceiptBodyModel bodyModel =
                                        UploadReceiptBodyModel(
                                            id: state.paymentInfo!.id,
                                            invoice: state.ReceiptFile);
                                    BlocProvider.of<BankInfoBlocs>(context)
                                        .add(UploadReceipt(bodyModel, context));
                                  },
                                ),
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 24,
                          ),
                        ],
                      ),
                    ),
                  ],
                );
            },
          )),
    );
  }

  String? _validate(BankInfoStates state, String field) {
    if (state.InvalidFields != null) if (state.InvalidFields!.invalid_fields
        .where((element) => element.field == field)
        .isNotEmpty) {
      return state.InvalidFields!.invalid_fields
          .firstWhere((element) => element.field == field)
          .message;
    }
    return null;
  }
}
