import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Address/model/Address_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/SignUp/model/SignUp_model.dart';

abstract class SignUpPersonalEvents {
  const SignUpPersonalEvents();
}

class Animate3 extends SignUpPersonalEvents {
  final double animateHeight;
  final double animateWidth;
  final double animateFontSize1;
  final double animateFontSize2;
  final FontWeight animateFontWeight;
  Animate3(this.animateHeight, this.animateWidth, this.animateFontSize1,
      this.animateFontSize2, this.animateFontWeight);
}

class SelectedCountry extends SignUpPersonalEvents {
  CountryModel? selectedCountry;
  SelectedCountry(this.selectedCountry);
}

class SelectedCity extends SignUpPersonalEvents {
  CityModel? selectedCity;
  SelectedCity(this.selectedCity);
}

class GetAllCountry extends SignUpPersonalEvents {
  int page;
  String search;
  GetAllCountry(this.page, {this.search = ''});
}

class GetAllCity extends SignUpPersonalEvents {
  int page;
  int country_id;
  String search;
  GetAllCity(this.page, this.country_id, {this.search = ''});
}

class SignUp extends SignUpPersonalEvents {
  SignUpBodyModel signUpBodyModel;
  BuildContext context;
  SignUp(this.signUpBodyModel, this.context);
}

class UpdateAddress extends SignUpPersonalEvents {
  AddressModel addressModel;
  BuildContext context;
  UpdateAddress(this.addressModel, this.context);
}

class signUpWithFacebook extends SignUpPersonalEvents {
  BuildContext context;
  signUpWithFacebook(this.context);
}

class signUpWithGmail extends SignUpPersonalEvents {
  BuildContext context;
  signUpWithGmail(this.context);
}
