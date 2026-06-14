import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SignUpBuisnessStates {
  double animateHeight;
  double animateWidth;
  double animateFontSize1;
  double animateFontSize2;
  FontWeight animateFontWeight;
  bool isOk;
  CategoryModel? selectedBusiness;
  CountryModel? selectedCountry;
  CityModel? selectedCity;
  List<CategoryModel> categories;
  List<CityModel> cities;
  List<CountryModel> countries;
  bool loadingCategories;
  bool loadingCities;
  bool loadingCountries;
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;
  SignUpBuisnessStates({
    this.animateHeight = 76,
    this.animateWidth = 27,
    this.animateFontSize1 = 16,
    this.animateFontSize2 = 30,
    this.animateFontWeight = FontWeight.w700,
    this.isOk = false,
    this.selectedBusiness = null,
    this.selectedCountry = null,
    this.selectedCity = null,
    this.categories = const [],
    this.countries = const [],
    this.cities = const [],
    this.loadingCategories = true,
    this.loadingCities = false,
    this.loadingCountries = true,
    this.currentState = StateEnum.start,
    this.errorMessage = '',
    this.InvalidFields,
  });

  SignUpBuisnessStates copyWith({
    double? animateHeight,
    double? animateWidth,
    double? animateFontSize1,
    double? animateFontSize2,
    FontWeight? animateFontWeight,
    bool? isOk,
    CategoryModel? selectedBusiness,
    CountryModel? selectedCountry,
    CityModel? selectedCity,
    List<CategoryModel>? categories,
    List<CountryModel>? countries,
    List<CityModel>? cities,
    bool? loadingCategories,
    bool? loadingCities,
    bool? loadingCountries,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
  }) {
    return SignUpBuisnessStates(
      animateHeight: animateHeight ?? this.animateHeight,
      animateWidth: animateWidth ?? this.animateWidth,
      animateFontSize1: animateFontSize1 ?? this.animateFontSize1,
      animateFontSize2: animateFontSize2 ?? this.animateFontSize2,
      animateFontWeight: animateFontWeight ?? this.animateFontWeight,
      isOk: isOk ?? this.isOk,
      selectedBusiness: selectedBusiness ?? this.selectedBusiness,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      selectedCity: selectedCity ?? this.selectedCity,
      categories: categories ?? this.categories,
      countries: countries ?? this.countries,
      cities: cities ?? this.cities,
      loadingCategories: loadingCategories ?? this.loadingCategories,
      loadingCities: loadingCities ?? this.loadingCities,
      loadingCountries: loadingCountries ?? this.loadingCountries,
      currentState: currentState ?? this.currentState,
      errorMessage: errorMessage ?? this.errorMessage,
      InvalidFields: InvalidFields ?? this.InvalidFields,
    );
  }
}
