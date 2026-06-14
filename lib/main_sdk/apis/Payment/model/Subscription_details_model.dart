import 'package:hashi/main_sdk/apis/Payment/model/Subscription_model.dart';

class SubscriptionDetailsModel {
  String? subscription_status;
  SubscriptionModel? subscription;
  SubscriptionDetailsModel({
    this.subscription_status,
    this.subscription,
  });

  SubscriptionDetailsModel.fromJson(Map<String, dynamic> json) {
    subscription_status = json['subscription_status'];
    if (json['subscription'] != null) {
      subscription = SubscriptionModel.fromJson(json['subscription']);
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["subscription_status"] = subscription_status;
    data["subscription"] = subscription;
    return data;
  }
}
