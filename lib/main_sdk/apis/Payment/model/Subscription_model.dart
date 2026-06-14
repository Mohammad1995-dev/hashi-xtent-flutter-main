import 'package:hashi/main_sdk/apis/Payment/model/PaymentInfo_model.dart';

class SubscriptionModel {
  int? id;
  int? days_total;
  int? days_consumed;
  int? days_left;
  PaymentInfoModel? payment;

  SubscriptionModel({
    this.id,
    this.days_total,
    this.days_consumed,
    this.days_left,
    this.payment,
  });

  SubscriptionModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    days_total = json['days_total'];
    days_consumed = json['days_consumed'];
    days_left = json['days_left'];
    payment = PaymentInfoModel.fromJson(json['payment']);
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["days_total"] = days_total;
    data["days_consumed"] = days_consumed;
    data["days_left"] = days_left;
    data["payment"] = payment;
    return data;
  }
}
