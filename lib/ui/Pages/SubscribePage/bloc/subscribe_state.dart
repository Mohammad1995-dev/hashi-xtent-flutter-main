import 'package:hashi/main_sdk/apis/Packages/model/Package_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SubscribeState {
  StateEnum currentState;
  List<PackageModel?>? packages;
  SubscribeState({
    this.currentState = StateEnum.start,
    this.packages,
  });

  SubscribeState copyWith(
      {List<PackageModel?>? packages, StateEnum? currentState}) {
    return SubscribeState(
      currentState: currentState ?? this.currentState,
      packages: packages ?? this.packages,
    );
  }
}
