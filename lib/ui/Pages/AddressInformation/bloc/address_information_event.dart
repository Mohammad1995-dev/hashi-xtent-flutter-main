import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Address/model/Address_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';

abstract class AddressInformationEvent {
  const AddressInformationEvent();
}

class SelectedCountry extends AddressInformationEvent {
  CountryModel? selectedCountry;
  SelectedCountry(this.selectedCountry);
}

class SelectedCity extends AddressInformationEvent {
  CityModel? selectedCity;
  SelectedCity(this.selectedCity);
}

class GetAllCountry extends AddressInformationEvent {
  int page;
  String search;
  GetAllCountry(this.page, {this.search = ''});
}

class GetAllCity extends AddressInformationEvent {
  int page;
  int country_id;
  String search;
  GetAllCity(this.page, this.country_id, {this.search = ''});
}

class UpdateAddress extends AddressInformationEvent {
  AddressModel addressModel;
  BuildContext context;
  UpdateAddress(this.addressModel, this.context);
}
