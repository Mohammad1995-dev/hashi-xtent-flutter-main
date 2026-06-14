import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/Payment/model/Bank_model.dart';
import 'package:hashi/main_sdk/apis/Payment/services/PaymentApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc() : super(PaymentState()) {
    on<getBanks>(_getBanks);
  }
  FutureOr<void> _getBanks(getBanks event, Emitter<PaymentState> emit) async {
    if (state.currentState == StateEnum.Success) {
      return;
    }
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response = await PaymentApi().getBanks();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<BankModel> Banks = [];
        for (var i = 0; i < _res.data.data['banks'].length; i++) {
          print(_res.data.data['banks'][i]);
          Banks.add(BankModel.fromJson(_res.data.data['banks'][i]));
        }
        emit(state.copyWith(Banks: Banks, currentState: StateEnum.Success));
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
}
