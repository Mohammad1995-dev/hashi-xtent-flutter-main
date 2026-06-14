import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SubscriptionsState {
  StateEnum currentState;
  List<PaymentInfoModel?>? payment;
  SubscriptionsState({
    this.currentState = StateEnum.loading,
    this.payment,
  });

  SubscriptionsState copyWith(
      {List<PaymentInfoModel?>? payment, StateEnum? currentState}) {
    return SubscriptionsState(
      currentState: currentState ?? this.currentState,
      payment: payment ?? this.payment,
    );
  }
}
