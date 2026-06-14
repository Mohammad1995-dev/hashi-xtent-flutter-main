import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/ContactUs/services/ContactUsApis.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/Subscription_details_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/Subscription_model.dart';
import 'package:hashi/main_sdk/apis/Payment/services/PaymentApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/subscriptionStatus.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/Setting/bloc/setting_event.dart';
import 'package:hashi/ui/Pages/Setting/bloc/setting_state.dart';

class SettingBloc extends Bloc<SettingEvent, SettingState> {
  SettingBloc() : super(SettingState()) {
    on<SendContactUs>(_sendContactUs);
    on<getSubscriptionDetails>(_getSubscriptionDetails);
  }

  void _sendContactUs(SendContactUs event, Emitter<SettingState> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await ContactUsApi().ContactUs(event.contactUsBodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        Navigator.of(event.context).pop();
        emit(state.copyWith(currentState: StateEnum.start));
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            InvalidFields: invalidFields,
            errorMessage: _res.data.message,
            currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  void _getSubscriptionDetails(
      getSubscriptionDetails event, Emitter<SettingState> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, detailsState: StateEnum.loading));
    List<PaymentInfoModel> payments = [];
    ResponseState<MessageModel> _response =
        await PaymentApi().getSubscriptionDetails();
    ResponseState<MessageModel> _response1 = await PaymentApi().getPayments();
    if (_response is SuccessState) {
      if (_response1 is SuccessState) {
        SuccessState<MessageModel> _res =
            _response1 as SuccessState<MessageModel>;
        if (_res.data.status) {
          for (var i = 0; i < _res.data.data['payment'].length; i++) {
            payments
                .add(PaymentInfoModel.fromJson(_res.data.data['payment'][i]));
          }
        } else {
          emit(state.copyWith(currentState: StateEnum.start));
          Fluttertoast.showToast(msg: _res.data.message);
          return;
        }
      } else if (_response1 is ErrorState) {
        ErrorState<MessageModel> _res = _response1 as ErrorState<MessageModel>;
        Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
        emit(state.copyWith(detailsState: StateEnum.start));
        return;
      }
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        SubscriptionDetailsModel details =
            SubscriptionDetailsModel.fromJson(_res.data.data);
        emit(state.copyWith(detailsState: StateEnum.start));
        if (details.subscription_status == SubscriptionStatus.DISABLED &&
            payments.length == 0) {
          Navigator.pushNamed(event.context, Routes.subscribePage);
        } else {
          Navigator.pushNamed(
            event.context,
            Routes.subscriptions,
            arguments: SubscriptionArguments(
              subscription: details.subscription,
              payments: payments,
            ),
          );
        }
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            InvalidFields: invalidFields,
            errorMessage: _res.data.message,
            detailsState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(detailsState: StateEnum.start));
    }
  }
}
