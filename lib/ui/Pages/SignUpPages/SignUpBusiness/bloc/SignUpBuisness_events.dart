import 'dart:ui';

import 'package:flutter/src/widgets/framework.dart';
import 'package:hashi/main_sdk/apis/Address/model/Address_model.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/SignUp/model/SignUp_model.dart';

abstract class SignUpBuisnessEvents {
  const SignUpBuisnessEvents();
}

class Animate2 extends SignUpBuisnessEvents {
  final double animateHeight;
  final double animateWidth;
  final double animateFontSize1;
  final double animateFontSize2;
  final FontWeight animateFontWeight;
  Animate2(this.animateHeight, this.animateWidth, this.animateFontSize1,
      this.animateFontSize2, this.animateFontWeight);
}

class ToggelCheck extends SignUpBuisnessEvents {
  bool isOk;
  ToggelCheck(this.isOk);
}

class SelectBuisness extends SignUpBuisnessEvents {
  CategoryModel? selectedBusiness;
  SelectBuisness(this.selectedBusiness);
}

class SelectedCountry extends SignUpBuisnessEvents {
  CountryModel? selectedCountry;
  SelectedCountry(this.selectedCountry);
}

class SelectedCity extends SignUpBuisnessEvents {
  CityModel? selectedCity;
  SelectedCity(this.selectedCity);
}

class GetAllBusinessCategory extends SignUpBuisnessEvents {}

class GetAllCountry extends SignUpBuisnessEvents {
  int page;
  String search;
  GetAllCountry(this.page, {this.search = ''});
}

class GetAllCity extends SignUpBuisnessEvents {
  int page;
  int country_id;
  String search;
  GetAllCity(this.page, this.country_id, {this.search = ''});
}

class SignUp extends SignUpBuisnessEvents {
  SignUpBodyModel signUpBodyModel;
  BuildContext context;
  SignUp(this.signUpBodyModel, this.context);
}

class UpdateAddress extends SignUpBuisnessEvents {
  AddressModel addressModel;
  BuildContext context;
  UpdateAddress(this.addressModel, this.context);
}
