import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/constants/app_theme.dart';
import 'package:hashi/constants/applocal.dart';
import 'package:hashi/constants/assets.dart';
import 'package:hashi/constants/langKeys.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/apis/Payment/services/PaymentApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/BankInfo/bloc/BankInfo_events.dart';
import 'package:hashi/ui/Pages/BankInfo/bloc/BankInfo_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';
import 'package:hashi/ui/Widgets/customeElevatedButton.dart';

class BankInfoBlocs extends Bloc<BankInfoEvents, BankInfoStates> {
  BankInfoBlocs() : super(BankInfoStates()) {
    on<UploadReceipt>(_uploadReceipt);
    on<createPayment>(_createPayment);
    on<GetReceiptFile>(_GetReceipt);
  }

  FutureOr<void> _createPayment(
      createPayment event, Emitter<BankInfoStates> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await PaymentApi().createPayment(event.bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        PaymentInfoModel paymentInfo;
        paymentInfo = PaymentInfoModel.fromJson(_res.data.data['payment']);
        /*if (state.ReceiptFile != null) {
          UploadReceiptBodyModel bodyModel = UploadReceiptBodyModel();
          bodyModel.id = paymentInfo.id;
          bodyModel.invoice = state.ReceiptFile;
        }
        */
        state.IBANController =
            TextEditingController(text: paymentInfo.bank!.iban!);
        state.accountHolderNameController =
            TextEditingController(text: paymentInfo.bank!.account_holder_name!);
        state.accountNumberController =
            TextEditingController(text: paymentInfo.bank!.account_number!);
        state.bankNameController =
            TextEditingController(text: paymentInfo.bank!.name!);
        state.otherInformationsCpntroller =
            TextEditingController(text: paymentInfo.bank!.other_info ?? '');
        state.swiftController =
            TextEditingController(text: paymentInfo.bank!.swift!);
        state.receiptIdController =
            TextEditingController(text: paymentInfo.code);
        emit(state.copyWith(
            IBANController: state.IBANController!,
            accountHolderNameController: state.accountHolderNameController,
            accountNumberController: state.accountNumberController,
            bankNameController: state.bankNameController,
            otherInformationsCpntroller: state.otherInformationsCpntroller,
            swiftController: state.swiftController,
            receiptIdController: state.receiptIdController,
            paymentInfo: paymentInfo,
            currentState: StateEnum.Success));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  FutureOr<void> _GetReceipt(
      GetReceiptFile event, Emitter<BankInfoStates> emit) {
    emit(state.copyWith(ReceiptFile: event.ReceiptFile));
  }

  FutureOr<void> _uploadReceipt(
      UploadReceipt event, Emitter<BankInfoStates> emit) async {
    emit(state.copyWith(
      UploadReceiptState: StateEnum.loading,
    ));
    ResponseState<MessageModel> _response =
        await PaymentApi().UploadReceipt(event.bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        PaymentInfoModel paymentInfo;
        paymentInfo = PaymentInfoModel.fromJson(_res.data.data['payment']);
        state.IBANController =
            TextEditingController(text: paymentInfo.bank!.iban!);
        state.accountHolderNameController =
            TextEditingController(text: paymentInfo.bank!.account_holder_name!);
        state.accountNumberController =
            TextEditingController(text: paymentInfo.bank!.account_number!);
        state.bankNameController =
            TextEditingController(text: paymentInfo.bank!.name!);
        state.otherInformationsCpntroller =
            TextEditingController(text: paymentInfo.bank!.other_info ?? '');
        state.swiftController =
            TextEditingController(text: paymentInfo.bank!.swift!);
        state.receiptIdController =
            TextEditingController(text: paymentInfo.code);
        emit(state.copyWith(
            IBANController: state.IBANController!,
            accountHolderNameController: state.accountHolderNameController,
            accountNumberController: state.accountNumberController,
            bankNameController: state.bankNameController,
            otherInformationsCpntroller: state.otherInformationsCpntroller,
            swiftController: state.swiftController,
            receiptIdController: state.receiptIdController,
            paymentInfo: paymentInfo,
            UploadReceiptState: StateEnum.Success));
        await confirmPayment(event.context);
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            errorMessage: _res.data.message,
            UploadReceiptState: StateEnum.start,
            InvalidFields: invalidFields));
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;

      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(UploadReceiptState: StateEnum.start));
    }
  }

  Future<dynamic> confirmPayment(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(10),
          topRight: Radius.circular(10),
        ),
      ),
      clipBehavior: Clip.hardEdge,
      builder: (context) {
        return Container(
          clipBehavior: Clip.hardEdge,
          padding: EdgeInsets.symmetric(horizontal: 5),
          height: 370,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.horizontal(
              left: Radius.circular(3),
              right: Radius.circular(3),
            ),
          ),
          child: ListView(
            physics: BouncingScrollPhysics(),
            padding: EdgeInsets.all(30),
            children: [
              Center(
                child: Container(
                  margin: EdgeInsets.only(bottom: 14),
                  height: 60,
                  width: 60,
                  child: Image.asset(
                    Assets.checkOk,
                  ),
                ),
              ),
              Center(
                child: Text(
                  getLang(context, LangKey.Success),
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Center(
                child: Text(
                  state.paymentInfo!.code!,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(
                height: 8,
              ),
              Center(
                child: Text(
                  getLang(context, LangKey.WireTransferMayTakesUpTo),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: AppColors.lightGrey,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              SizedBox(
                height: 40,
              ),
              CustomeElevatedButton(
                type: 3,
                text: getLang(context, LangKey.continuee),
                onPressedFun: () {
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    Routes.mainPage,
                    (route) => false,
                  );
                },
              )
            ],
          ),
        );
      },
    );
  }
}
