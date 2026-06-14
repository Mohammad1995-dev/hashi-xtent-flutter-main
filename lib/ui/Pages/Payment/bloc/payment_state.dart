import 'package:hashi/main_sdk/apis/Payment/model/Bank_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class PaymentState {
  StateEnum currentState;

  String errorMessage;
  List<BankModel> Banks;
  PaymentState({
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.Banks = const [],
  });

  PaymentState copyWith({
    StateEnum? currentState,
    String? errorMessage,
    List<BankModel>? Banks,
  }) {
    return PaymentState(
      currentState: currentState ?? this.currentState,
      Banks: Banks ?? this.Banks,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }
}
