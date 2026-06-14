import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/PrivacyAndTerms/services/PrivacyAndTermsApis.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/TermsAndConditions/bloc/terms_event.dart';
import 'package:hashi/ui/Pages/TermsAndConditions/bloc/terms_state.dart';
import 'package:webview_flutter/webview_flutter.dart';

class TermsBlocs extends Bloc<TermsEvents, TermsStates> {
  TermsBlocs() : super(TermsStates()) {
    on<getTerms>(_getTerms);
  }

  void _getTerms(getTerms event, Emitter<TermsStates> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    var _response = await PrivacyAndTermsApi().getTerms();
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
