import 'package:flutter/src/widgets/framework.dart';

class ForgetPasswordEvents {}

class Animate extends ForgetPasswordEvents {}

class SetEmailEvent extends ForgetPasswordEvents {
  String? email;
  BuildContext context;

  SetEmailEvent(this.email, this.context);
}
