import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/UpdatePassword/model/UpdatePassBody_model.dart';

class SecurityEvent {}

class UpdatePass extends SecurityEvent {
  UpdatePassBodyModel updatePassBodyModel;
  BuildContext context;
  UpdatePass(this.updatePassBodyModel, this.context);
}
