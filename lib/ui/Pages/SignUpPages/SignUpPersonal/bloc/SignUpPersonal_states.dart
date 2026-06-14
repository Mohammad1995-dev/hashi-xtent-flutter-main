import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SignUpPersonalStates {
  double animateHeight;
  double animateWidth;
  double animateFontSize1;
  double animateFontSize2;
  FontWeight animateFontWeight;
  CountryModel? selectedCountry;
  CityModel? selectedCity;
  List<CityModel> cities;
  List<CountryModel> countries;
  bool loadingCities;
  bool loadingCountries;
  bool loadingSocial;
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;

  SignUpPersonalStates({
    this.animateHeight = 282,
    this.animateWidth = 27,
    this.animateFontSize1 = 16,
    this.animateFontSize2 = 30,
    this.animateFontWeight = FontWeight.w700,
    this.selectedCountry = null,
    this.selectedCity = null,
    this.countries = const [],
    this.cities = const [],
    this.loadingCities = false,
    this.loadingCountries = true,
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
    this.loadingSocial = false,
  });

  SignUpPersonalStates copyWith({
    double? animateHeight,
    double? animateWidth,
    double? animateFontSize1,
    double? animateFontSize2,
    FontWeight? animateFontWeight,
    CountryModel? selectedCountry,
    CityModel? selectedCity,
    List<CountryModel>? countries,
    List<CityModel>? cities,
    bool? loadingCities,
    bool? loadingCountries,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
    bool? loadingSocial,
  }) {
    return SignUpPersonalStates(
      animateHeight: animateHeight ?? this.animateHeight,
      animateWidth: animateWidth ?? this.animateWidth,
      animateFontSize1: animateFontSize1 ?? this.animateFontSize1,
      animateFontSize2: animateFontSize2 ?? this.animateFontSize2,
      animateFontWeight: animateFontWeight ?? this.animateFontWeight,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedCity: selectedCity ?? this.selectedCity,
      countries: countries ?? this.countries,
      cities: cities ?? this.cities,
      loadingCities: loadingCities ?? this.loadingCities,
      loadingCountries: loadingCountries ?? this.loadingCountries,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
      loadingSocial: loadingSocial ?? this.loadingSocial,
    );
  }
}
