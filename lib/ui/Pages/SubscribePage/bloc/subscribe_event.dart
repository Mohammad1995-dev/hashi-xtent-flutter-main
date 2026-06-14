part of 'subscribe_bloc.dart';

abstract class SubscribeEvent {}

class GetPackagesEvent extends SubscribeEvent {
  GetPackagesEvent();
}
