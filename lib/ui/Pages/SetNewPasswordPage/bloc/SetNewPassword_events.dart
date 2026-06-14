import 'package:flutter/src/widgets/framework.dart';
import 'package:hashi/main_sdk/apis/SetNewPassword/model/NewPassBody_model.dart';

class SetNewPasswordEvents {}

class Animate extends SetNewPasswordEvents {}

class setNewPassEvent extends SetNewPasswordEvents {
  NewPassBody_model body_model;
  BuildContext context;

  setNewPassEvent(this.body_model, this.context);
}
