import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:hashi/constants/Social.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Address/services/AddressApis.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/City/services/CityApis.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Country/services/CountryApis.dart';
import 'package:hashi/main_sdk/apis/Notification/DeviceTypes.dart';
import 'package:hashi/main_sdk/apis/Notification/services/NotificationApis.dart';
import 'package:hashi/main_sdk/apis/SignUp/services/SignUpApis.dart';
import 'package:hashi/main_sdk/apis/Social/models/SocialBody_model.dart';
import 'package:hashi/main_sdk/apis/Social/services/SocialApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpPersonal/bloc/SignUpPersonal_states.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';

class SignUpPersonalBlocs
    extends Bloc<SignUpPersonalEvents, SignUpPersonalStates> {
  SignUpPersonalBlocs() : super(SignUpPersonalStates()) {
    on<Animate3>(_animatEvent);
    on<SelectedCountry>(_selectCountryEvent);
    on<SelectedCity>(_selectCityEvent);
    on<GetAllCountry>(_getAllCountryEvent);
    on<GetAllCity>(_getAllCityEvent);
    on<SignUp>(_signUpEvent);
    on<UpdateAddress>(_updateAddressEvent);
    on<signUpWithFacebook>(_signUpWithFacebook);
    on<signUpWithGmail>(_signUpWithGmail);
  }

  void _animatEvent(Animate3 event, Emitter<SignUpPersonalStates> emit) async {
    await Future.delayed(
      const Duration(milliseconds: 40),
      () {
        print("animateHeight is ${event.animateHeight}");
        emit(state.copyWith(
          animateHeight: event.animateHeight,
          animateWidth: event.animateWidth,
          animateFontSize1: event.animateFontSize1,
          animateFontSize2: event.animateFontSize2,
          animateFontWeight: event.animateFontWeight,
        ));
      },
    );
  }

  void _selectCountryEvent(
      SelectedCountry event, Emitter<SignUpPersonalStates> emit) async {
    print("selectedCountry is ${event.selectedCountry}");
    emit(state.copyWith(selectedCountry: event.selectedCountry, cities: []));
  }

  void _selectCityEvent(
      SelectedCity event, Emitter<SignUpPersonalStates> emit) async {
    print("selectedCity is ${event.selectedCity}");
    emit(state.copyWith(selectedCity: event.selectedCity));
  }

  void _getAllCountryEvent(
      GetAllCountry event, Emitter<SignUpPersonalStates> emit) async {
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
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  void _getAllCityEvent(
      GetAllCity event, Emitter<SignUpPersonalStates> emit) async {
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
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  void _signUpEvent(SignUp event, Emitter<SignUpPersonalStates> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await SignUpApi().SignUpRequest(event.signUpBodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        Navigator.pushNamed(
          event.context,
          Routes.otpVerification,
          arguments: IntArguments(
            OTPType: 2,
            Hash: _res.data.data["hash"],
            email: event.signUpBodyModel.email,
          ),
        );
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
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  void _updateAddressEvent(
      UpdateAddress event, Emitter<SignUpPersonalStates> emit) async {
    ErrorsInvalidFieldsModel invalidFields = ErrorsInvalidFieldsModel([]);
    emit(state.copyWith(
        InvalidFields: invalidFields, currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await AddressApi().UpdateAddress(event.addressModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        UserModel user = UserModel.fromJson(_res.data.data['user']);
        LocalStorageService().saveUserModel(user);

        LocalStorageService().loginType = user.type!.toUpperCase();
        AppLoginType.type = user.type!.toUpperCase().toString();

        Navigator.pushNamed(event.context, Routes.mainPage);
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
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  FutureOr<void> _signUpWithFacebook(
      signUpWithFacebook event, Emitter<SignUpPersonalStates> emit) async {
    UserCredential? user = await Social.signInWithFacebook();
    if (user == null) {
      return;
    }
    emit(state.copyWith(loadingSocial: true));

    SocialBodyModel bodyModel = SocialBodyModel(
        driver: 'facebook',
        email: user.user!.email,
        locale: LocalStorageService().language ?? 'en',
        token: user.credential!.accessToken,
        type: 'PERSONAL');

    ResponseState<MessageModel> _response =
        await SocialApi().SocialRequest(bodyModel);

    emit(state.copyWith(loadingSocial: false));
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        if (await saveData(_res))
          Navigator.pushNamed(event.context, Routes.mainPage);
        else
          Navigator.pushNamed(event.context, Routes.signUpPersonalExtra);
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
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  FutureOr<void> _signUpWithGmail(
      signUpWithGmail event, Emitter<SignUpPersonalStates> emit) async {
    UserCredential? user = await Social.signInWithGoogle();
    if (user == null) {
      return;
    }
    emit(state.copyWith(loadingSocial: true));

    SocialBodyModel bodyModel = SocialBodyModel(
        driver: 'google',
        email: user.user!.email,
        locale: LocalStorageService().language ?? 'en',
        token: user.credential!.accessToken,
        type: 'PERSONAL');

    ResponseState<MessageModel> _response =
        await SocialApi().SocialRequest(bodyModel);

    emit(state.copyWith(loadingSocial: false));
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        if (await saveData(_res))
          Navigator.pushNamed(event.context, Routes.mainPage);
        else
          Navigator.pushNamed(event.context, Routes.signUpPersonalExtra);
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
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  Future<bool> saveData(SuccessState<MessageModel> _res) async {
    UserModel user = UserModel.fromJson(_res.data.data['user']);
    LocalStorageService().loginType = user.type!.toUpperCase();
    LocalStorageService().saveUserModel(user);
    LocalStorageService().token = "Bearer " + _res.data.data['token'];
    AppLoginType.type = user.type!.toUpperCase().toString();
    if (LocalStorageService().FCMtoken != null) {
      ResponseState<MessageModel> _res = await NotificationApi().SaveToken(
          fcmToken: LocalStorageService().FCMtoken!,
          deviceType: DeviceTypes.android);
      if (_res is SuccessState) {}
    }
    if (user.country == null ||
        user.city == null ||
        user.address == null ||
        user.address == "") {
      return false;
    }
    return true;
  }
}
