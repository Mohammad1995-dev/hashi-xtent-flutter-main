import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class BankInfoStates {
  StateEnum currentState;
  StateEnum UploadReceiptState;
  PaymentInfoModel? paymentInfo;
  String errorMessage;
  TextEditingController? bankNameController;
  TextEditingController? accountNumberController;
  TextEditingController? accountHolderNameController;
  TextEditingController? IBANController;
  TextEditingController? swiftController;
  TextEditingController? receiptIdController;
  File? ReceiptFile;
  TextEditingController? otherInformationsCpntroller =
      new TextEditingController();
  ErrorsInvalidFieldsModel? InvalidFields;

  BankInfoStates(
      {this.paymentInfo = null,
      this.currentState = StateEnum.start,
      this.UploadReceiptState = StateEnum.start,
      this.errorMessage = '',
      this.bankNameController,
      this.receiptIdController,
      this.swiftController,
      this.accountHolderNameController,
      this.IBANController,
      this.accountNumberController,
      this.otherInformationsCpntroller,
      this.ReceiptFile = null,
      this.InvalidFields = null});
  BankInfoStates copyWith({
    TextEditingController? bankNameController,
    TextEditingController? receiptIdController,
    TextEditingController? swiftController,
    TextEditingController? accountHolderNameController,
    TextEditingController? IBANController,
    TextEditingController? accountNumberController,
    TextEditingController? otherInformationsCpntroller,
    StateEnum? currentState,
    String? errorMessage,
    PaymentInfoModel? paymentInfo,
    File? ReceiptFile,
    StateEnum? UploadReceiptState,
    ErrorsInvalidFieldsModel? InvalidFields,
  }) {
    return BankInfoStates(
      bankNameController: bankNameController ?? this.bankNameController,
      receiptIdController: receiptIdController ?? this.receiptIdController,
      swiftController: swiftController ?? this.swiftController,
      accountHolderNameController:
          accountHolderNameController ?? this.accountHolderNameController,
      IBANController: IBANController ?? this.IBANController,
      accountNumberController:
          accountNumberController ?? this.accountNumberController,
      otherInformationsCpntroller:
          otherInformationsCpntroller ?? this.otherInformationsCpntroller,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      paymentInfo: paymentInfo ?? this.paymentInfo,
      ReceiptFile: ReceiptFile ?? this.ReceiptFile,
      UploadReceiptState: UploadReceiptState ?? this.UploadReceiptState,
      InvalidFields: InvalidFields,
    );
  }
}
