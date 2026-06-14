import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsStates {
  StateEnum currentState;
  WebViewController? webViewController;

  TermsStates({
    this.currentState = StateEnum.start,
    this.webViewController = null,
  });

  TermsStates copyWith(
      {WebViewController? webViewController, StateEnum? currentState}) {
    return TermsStates(
      currentState: currentState ?? this.currentState,
      webViewController: webViewController ?? this.webViewController,
    );
  }
}
