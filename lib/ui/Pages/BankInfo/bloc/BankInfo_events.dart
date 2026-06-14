import 'dart:io';

import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Payment/model/CreatePayment_body_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/UploadReceipt_body_model.dart';

abstract class BankInfoEvents {
  const BankInfoEvents();
}

class createPayment extends BankInfoEvents {
  PaymentBodyModel bodyModel;
  BuildContext context;
  createPayment(this.bodyModel, this.context);
}

class GetReceiptFile extends BankInfoEvents {
  File? ReceiptFile;
  GetReceiptFile(this.ReceiptFile);
}

class UploadReceipt extends BankInfoEvents {
  UploadReceiptBodyModel bodyModel;
  BuildContext context;
  UploadReceipt(this.bodyModel, this.context);
}
