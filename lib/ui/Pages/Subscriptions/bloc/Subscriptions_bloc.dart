import 'package:bloc/bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/apis/Payment/services/PaymentApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

import 'Subscriptions_state.dart';
part 'Subscriptions_event.dart';

class SubscriptionsBloc extends Bloc<SubscriptionsEvent, SubscriptionsState> {
  SubscriptionsBloc() : super(SubscriptionsState()) {
    on<GetPaymentsEvent>(_getPackagesEvent);
  }
  void _getPackagesEvent(
      GetPaymentsEvent event, Emitter<SubscriptionsState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));

    ResponseState<MessageModel> _response = await PaymentApi().getPayments();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<PaymentInfoModel> payments = [];
        for (var i = 0; i < _res.data.data['payment'].length; i++) {
          payments.add(PaymentInfoModel.fromJson(_res.data.data['payment'][i]));
        }
        emit(
          state.copyWith(
            payment: payments,
            currentState: StateEnum.Success,
          ),
        );
      } else {
        emit(state.copyWith(currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }
}
