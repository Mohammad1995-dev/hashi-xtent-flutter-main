import 'package:bloc/bloc.dart';
import 'package:hashi/main_sdk/apis/Feature/model/Feature_model.dart';
import 'package:hashi/main_sdk/apis/Feature/services/FeatureApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
part 'features_event.dart';
part 'features_state.dart';

class FeaturesBloc extends Bloc<FeaturesEvent, FeaturesState> {
  FeaturesBloc() : super(FeaturesState()) {
    on<GetFeaturesEvent>(_getFeatureEvent);
  }
  void _getFeatureEvent(
      GetFeaturesEvent event, Emitter<FeaturesState> emit) async {
    emit(state.copyWith(loading: true));

    ResponseState<MessageModel> _response = await FeatureApi().getFeatures();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        FeatureModel featurePersonal =
            FeatureModel.fromJson(_res.data.data['personal_features']);
        FeatureModel featureBusiness =
            FeatureModel.fromJson(_res.data.data['business_features']);
        emit(state.copyWith(
            loading: false,
            businessFeatures: featureBusiness.arr,
            personalFeatures: featurePersonal.arr));
      } else {}
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
    }
  }
}
