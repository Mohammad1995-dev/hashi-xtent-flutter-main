import 'package:bloc/bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/Feature/model/Feature_model.dart';
import 'package:hashi/main_sdk/apis/Feature/services/FeatureApis.dart';
import 'package:hashi/main_sdk/apis/Packages/model/Package_model.dart';
import 'package:hashi/main_sdk/apis/Packages/services/PackagesApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

import 'subscribe_state.dart';
part 'subscribe_event.dart';

class SubscribeBloc extends Bloc<SubscribeEvent, SubscribeState> {
  SubscribeBloc() : super(SubscribeState()) {
    on<GetPackagesEvent>(_getPackagesEvent);
  }
  void _getPackagesEvent(
      GetPackagesEvent event, Emitter<SubscribeState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));

    ResponseState<MessageModel> _response = await PackagesApi().getPackages();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<PackageModel> packages = [];
        for (var i = 0; i < _res.data.data['packages'].length; i++) {
          packages.add(PackageModel.fromJson(_res.data.data['packages'][i]));
        }
        emit(
          state.copyWith(
            packages: packages,
            currentState: StateEnum.Success,
          ),
        );
      } else {
        emit(state.copyWith(currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }
}
