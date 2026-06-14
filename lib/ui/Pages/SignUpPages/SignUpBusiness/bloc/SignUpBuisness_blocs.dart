import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Address/services/AddressApis.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/Category/services/CategoryApis.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/City/services/CityApis.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Country/services/CountryApis.dart';
import 'package:hashi/main_sdk/apis/SignUp/services/SignUpApis.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/routes.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_events.dart';
import 'package:hashi/ui/Pages/SignUpPages/SignUpBusiness/bloc/SignUpBuisness_states.dart';
import 'package:hashi/ui/Widgets/customWidgets.dart';

/*
class SignUpBuisnessBlocs
    extends Bloc<SignUpBuisnessEvents, SignUpBuisnessStates> {
  SignUpBuisnessBlocs() : super(SignUpBuisnessStates()) {}
}
*/
class SignUpBuisnessBlocs
    extends Bloc<SignUpBuisnessEvents, SignUpBuisnessStates> {
  SignUpBuisnessBlocs() : super(SignUpBuisnessStates()) {
    on<Animate2>(_animatEvent);
    on<ToggelCheck>(_toggelCheckEvent);
    on<SelectBuisness>(_selectBuisnessEvent);
    on<SelectedCountry>(_selectCountryEvent);
    on<SelectedCity>(_selectCityEvent);
    on<GetAllBusinessCategory>(_getAllBusinessCategoryEvent);
    on<GetAllCountry>(_getAllCountryEvent);
    on<GetAllCity>(_getAllCityEvent);
    on<SignUp>(_signUpEvent);
    on<UpdateAddress>(_updateAddressEvent);
  }

  void _animatEvent(Animate2 event, Emitter<SignUpBuisnessStates> emit) async {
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

  void _toggelCheckEvent(
      ToggelCheck event, Emitter<SignUpBuisnessStates> emit) async {
    print("isOk is ${event.isOk}");
    emit(state.copyWith(isOk: event.isOk));
  }

  void _selectBuisnessEvent(
      SelectBuisness event, Emitter<SignUpBuisnessStates> emit) async {
    print("selectedBusiness is ${event.selectedBusiness}");
    emit(state.copyWith(selectedBusiness: event.selectedBusiness));
  }

  void _selectCountryEvent(
      SelectedCountry event, Emitter<SignUpBuisnessStates> emit) async {
    print("selectedCountry is ${event.selectedCountry}");
    emit(state.copyWith(selectedCountry: event.selectedCountry, cities: []));
  }

  void _selectCityEvent(
      SelectedCity event, Emitter<SignUpBuisnessStates> emit) async {
    print("selectedCity is ${event.selectedCity}");
    emit(state.copyWith(selectedCity: event.selectedCity));
  }

  void _getAllBusinessCategoryEvent(
      GetAllBusinessCategory event, Emitter<SignUpBuisnessStates> emit) async {
    ResponseState<MessageModel> _response = await CategoryApi().getCategories();
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<CategoryModel> Categories = [];
        for (var i = 0; i < _res.data.data['content'].length; i++) {
          Categories.add(CategoryModel.fromJson(_res.data.data['content'][i]));
        }
        emit(state.copyWith(categories: Categories, loadingCategories: false));
      } else {
        Fluttertoast.showToast(msg: _res.data.message);
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  void _getAllCountryEvent(
      GetAllCountry event, Emitter<SignUpBuisnessStates> emit) async {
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
      GetAllCity event, Emitter<SignUpBuisnessStates> emit) async {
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
    }
  }

  void _signUpEvent(SignUp event, Emitter<SignUpBuisnessStates> emit) async {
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
            OTPType: 1,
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
      showErrorDialog(event.context, _res.errorMessage.error!.message,
          ErrorsInvalidFieldsModel([]));
      emit(state.copyWith(currentState: StateEnum.start));
    }
  }

  void _updateAddressEvent(
      UpdateAddress event, Emitter<SignUpBuisnessStates> emit) async {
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

        Navigator.pushNamed(event.context, Routes.subscribePage);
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
