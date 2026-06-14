import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PriacyPolisyStates {
  StateEnum currentState;
  WebViewController? webViewController;

  PriacyPolisyStates({
    this.currentState = StateEnum.start,
    this.webViewController = null,
  });

  PriacyPolisyStates copyWith(
      {WebViewController? webViewController, StateEnum? currentState}) {
    return PriacyPolisyStates(
      currentState: currentState ?? this.currentState,
      webViewController: webViewController ?? this.webViewController,
    );
  }
}
