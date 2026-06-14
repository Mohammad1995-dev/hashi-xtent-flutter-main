import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class AddressInformationState {
  CategoryModel? selectedBusiness;
  CountryModel? selectedCountry;
  CityModel? selectedCity;
  List<CategoryModel> categories;
  List<CityModel> cities;
  List<CountryModel> countries;
  UserModel? currentUser;
  bool loadingCategories;
  bool loadingCities;
  bool loadingCountries;
  StateEnum currentState;
  String errorMessage;
  ErrorsInvalidFieldsModel? InvalidFields;
  AddressInformationState({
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
    this.currentUser,
  });

  AddressInformationState copyWith({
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
    UserModel? currentUser,
  }) {
    return AddressInformationState(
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
      currentUser: currentUser ?? this.currentUser,
    );
  }
}
