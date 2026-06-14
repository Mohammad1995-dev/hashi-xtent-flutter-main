import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Address/services/AddressApis.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/City/services/CityApis.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Country/services/CountryApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/AddressInformation/bloc/address_information_event.dart';
import 'package:hashi/ui/Pages/AddressInformation/bloc/address_information_state.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

class AddressInformationBloc
    extends Bloc<AddressInformationEvent, AddressInformationState> {
  AddressInformationBloc() : super(AddressInformationState()) {
    on<SelectedCountry>(_selectCountryEvent);
    on<SelectedCity>(_selectCityEvent);
    on<GetAllCountry>(_getAllCountryEvent);
    on<GetAllCity>(_getAllCityEvent);
    on<UpdateAddress>(_updateAddressEvent);
  }

  void _selectCountryEvent(
      SelectedCountry event, Emitter<AddressInformationState> emit) async {
    print("selectedCountry is ${event.selectedCountry}");
    emit(state.copyWith(selectedCountry: event.selectedCountry, cities: []));
  }

  void _selectCityEvent(
      SelectedCity event, Emitter<AddressInformationState> emit) async {
    print("selectedCity is ${event.selectedCity}");
    emit(state.copyWith(selectedCity: event.selectedCity));
  }

  void _getAllCountryEvent(
      GetAllCountry event, Emitter<AddressInformationState> emit) async {
    ResponseState<MessageModel> _response =
        await CountryApi().getCountries(event.page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<CountryModel> Countries = [];
        for (var i = 0; i < _res.data.data['data'].length; i++) {
          Countries.add(CountryModel.fromJson(_res.data.data['data'][i]));
        }
        emit(state.copyWith(countries: Countries, loadingCountries: false));
        UserModel? currentUser = LocalStorageService().loadUserModel()!;
        if (currentUser.country != null) {
          emit(state.copyWith(
              selectedCountry: Countries.firstWhere(
                  (e) => e.id == currentUser.country!.id)));
          await _getAllCityEvent(GetAllCity(1, currentUser.country!.id!), emit,
              fromUser: true);
        }
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  FutureOr _getAllCityEvent(
      GetAllCity event, Emitter<AddressInformationState> emit,
      {bool fromUser = false}) async {
    emit(state.copyWith(loadingCities: true));
    ResponseState<MessageModel> _response =
        await CityApi().getCities(event.page, event.country_id);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<CityModel> Cities = [];
        for (var i = 0; i < _res.data.data['data'].length; i++) {
          Cities.add(CityModel.fromJson(_res.data.data['data'][i]));
        }
        emit(state.copyWith(cities: Cities, loadingCities: false));
        if (fromUser) {
          UserModel? currentUser = LocalStorageService().loadUserModel()!;
          if (currentUser.city != null) {
            emit(state.copyWith(
                selectedCity:
                    Cities.firstWhere((e) => e.id! == currentUser.city!.id)));
          }
        }
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  void _updateAddressEvent(
      UpdateAddress event, Emitter<AddressInformationState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await AddressApi().UpdateAddress(event.addressModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        UserModel user = UserModel.fromJson(_res.data.data['user']);

        LocalStorageService().loginType = user.type!.toUpperCase();
        AppLoginType.type = user.type!.toUpperCase().toString();
        LocalStorageService().saveUserModel(user);

        Navigator.of(event.context).pop();
        emit(state.copyWith(currentState: StateEnum.start));
      } else {
        ErrorsInvalidFieldsModel invalidFields =
            ErrorsInvalidFieldsModel.fromJson(_res.data.errors);
        emit(state.copyWith(
            InvalidFields: invalidFields,
            errorMessage: _res.data.message,
            currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }
}
