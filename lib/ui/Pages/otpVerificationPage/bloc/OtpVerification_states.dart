import 'package:hashi/main_sdk/enum/state_enum.dart';

class OtpVerificationStates {
  double animateHeight;
  int OTPType = 0;
  StateEnum currentState;
  OtpVerificationStates({
    this.animateHeight = 0,
    this.OTPType = 0,
    this.currentState = StateEnum.start,
  });

  OtpVerificationStates copyWith(
      {double? animateHeight, int? OTPType, StateEnum? currentState}) {
    return OtpVerificationStates(
      animateHeight: animateHeight ?? this.animateHeight,
      OTPType: OTPType ?? this.OTPType,
      currentState: currentState ?? this.currentState,
    );
  }
}
