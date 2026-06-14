import 'package:flutter/src/widgets/framework.dart';

class PaymentEvent {}

class getBanks extends PaymentEvent {
  BuildContext context;

  getBanks(this.context);
}
