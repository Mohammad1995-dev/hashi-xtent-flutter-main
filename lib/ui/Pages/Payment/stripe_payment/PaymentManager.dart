import 'dart:developer';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../../../../main_sdk/apis/Payment/model/PaymentInfoStripeModel.dart';
import '../../../../main_sdk/apis/Payment/services/PaymentApis.dart';
import '../../../../main_sdk/apis/core/models/common/message_model.dart';
import '../../../../main_sdk/apis/core/models/common/result_class.dart';
import '../../../../main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import '../../../../routes.dart';
import '../../../Widgets/customWidgets.dart';

abstract class PaymentManager {
  static Future<void> makePayment(BuildContext context) async {
    try {
      // TODO: Create Payment intent
      var paymentIntent = await createPayment(context);

      // TODO: Initialte Payment Sheet
      await Stripe.instance
          .initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: paymentIntent?.transaction_hash,
          applePay: null,
          googlePay: null,
          style: ThemeMode.light,
          merchantDisplayName: 'SomeMerchantName',
        ),
      )
          .then((value) {
        log("Success");
      });

      // TODO: now finally display payment sheeet
      displayPaymentSheet(context, paymentIntent!); // Payment Sheet
    } catch (e, s) {
      String ss = "exception 1 :$e";
      String s2 = "reason :$s";
      log("exception 1:$e");
    }
  }

  static Future<PaymentInfoStripeModel?> createPayment(
      BuildContext context) async {
    ResponseState<MessageModel> _response =
        await PaymentApi().createPaymentStripe();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        PaymentInfoStripeModel paymentInfo;
        paymentInfo =
            PaymentInfoStripeModel.fromJson(_res.data.data['payment']);

        return paymentInfo;
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
    }
    return null;
  }

  static Future<void> checkPayment(
      BuildContext context, PaymentInfoStripeModel paymentInfo) async {
    ResponseState<MessageModel> _response =
        await PaymentApi().checkPaymentStripe(paymentInfo.id.toString());
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        PaymentInfoStripeModel paymentInfoCheck;
        paymentInfoCheck =
            PaymentInfoStripeModel.fromJson(_res.data.data['payment']);
        // displayPaymentSheet(context);
        if (paymentInfoCheck.sys_status == "PAID") {
          Navigator.pushNamed(context, Routes.mainPage);
        }
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
    }
  }

  static displayPaymentSheet(
      BuildContext context, PaymentInfoStripeModel paymentInfo) async {
    try {
      await Stripe.instance.presentPaymentSheet().then((value) async {
        // showDialog(
        //   context: context,
        //   builder: (_) => AlertDialog(
        //     content: Column(
        //       mainAxisSize: MainAxisSize.min,
        //       children: [
        //         Row(
        //           children: const [
        //             Padding(
        //               padding: EdgeInsets.symmetric(horizontal: 10),
        //               child: Icon(
        //                 Icons.check_circle,
        //                 color: Colors.green,
        //               ),
        //             ),
        //             Text("Payment Successfull"),
        //           ],
        //         ),
        //       ],
        //     ),
        //   ),
        // );
        await checkPayment(context, paymentInfo);
      }).onError((error, stackTrace) {
        String ss = "exception 2 :$error";
        String s2 = "reason :$stackTrace";
      });
    } on StripeException catch (e) {
      print('Error is:---> $e');
      String ss = "exception 3 :$e";
    } catch (e) {
      log('$e');
    }
  }
}
