import 'package:flutter/material.dart';

class OtpVerificationEvents {}

class Animate extends OtpVerificationEvents {
  final double animateHeight;
  Animate(
    this.animateHeight,
  );
}

class SignUpConfirm extends OtpVerificationEvents {
  int OTPType;
  String hash;
  String Code;
  BuildContext context;

  SignUpConfirm(this.OTPType, this.hash, this.Code, this.context);
}
