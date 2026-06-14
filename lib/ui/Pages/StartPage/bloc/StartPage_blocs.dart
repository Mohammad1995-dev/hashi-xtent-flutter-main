import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hashi/ui/Pages/StartPage/bloc/StartPage_events.dart';
import 'package:hashi/ui/Pages/StartPage/bloc/StartPage_states.dart';

class StartPageBlocs extends Bloc<StartPageEvents, StartPageStates> {
  StartPageBlocs() : super(StartPageStates()) {
    on<Animate>(_animatEvent);
  }

  void _animatEvent(Animate event, Emitter<StartPageStates> emit) async {
    await Future.delayed(
      const Duration(milliseconds: 30),
      () {
        print("animatePadding is ${event.animatePadding}");
        emit(state.copyWith(animatePadding: event.animatePadding));
      },
    );
  }
}
