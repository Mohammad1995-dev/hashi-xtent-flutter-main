import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/ContactUs/model/ContactUs_model.dart';

class SettingEvent {}

class SendContactUs extends SettingEvent {
  ContactUsBodyModel contactUsBodyModel;
  BuildContext context;
  SendContactUs(this.contactUsBodyModel, this.context);
}

class getSubscriptionDetails extends SettingEvent {
  BuildContext context;
  getSubscriptionDetails(this.context);
}
