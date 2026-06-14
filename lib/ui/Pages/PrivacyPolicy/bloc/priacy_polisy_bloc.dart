import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/PrivacyAndTerms/services/PrivacyAndTermsApis.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/PrivacyPolicy/bloc/priacy_polisy_event.dart';
import 'package:hashi/ui/Pages/PrivacyPolicy/bloc/priacy_polisy_state.dart';
import 'package:webview_flutter/webview_flutter.dart';

class PrivacyPolisyBlocs extends Bloc<PriacyPolisyEvents, PriacyPolisyStates> {
  PrivacyPolisyBlocs() : super(PriacyPolisyStates()) {
    on<getPrivacy>(_getPrivacy);
  }

  void _getPrivacy(getPrivacy event, Emitter<PriacyPolisyStates> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    var _response = await PrivacyAndTermsApi().getPrivacy();
    try {
      WebViewController? _webViewController = WebViewController();
      _webViewController.loadHtmlString(_response.toString());
      emit(state.copyWith(
          webViewController: _webViewController,
          currentState: StateEnum.Success));
    } catch (e) {
      Fluttertoast.showToast(msg: 'something went wrong');
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }
}
