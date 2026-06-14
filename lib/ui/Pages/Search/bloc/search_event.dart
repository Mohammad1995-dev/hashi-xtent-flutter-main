import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Search/model/Search_model.dart';

abstract class SearchEvent {
  const SearchEvent();
}

class ListRecentEvent extends SearchEvent {
  final List<String>? listRecent;
  ListRecentEvent(this.listRecent);
}

class NoCompaniesEvent extends SearchEvent {
  bool noCompanies;
  NoCompaniesEvent({this.noCompanies = true});
}

class NoReelsEvent extends SearchEvent {
  bool noReels;
  NoReelsEvent({this.noReels = true});
}

class NoPostsEvent extends SearchEvent {
  bool noPosts;
  NoPostsEvent({this.noPosts = true});
}

class ClearBusinessEvent extends SearchEvent {}

class ClearCountryEvent extends SearchEvent {}

class ClearCityEvent extends SearchEvent {}

class ClearListRecentEvent extends SearchEvent {}

class SelectBuisness extends SearchEvent {
  CategoryModel? selectedBusiness;
  SelectBuisness(this.selectedBusiness);
}

class SelectedCountry extends SearchEvent {
  CountryModel? selectedCountry;
  SelectedCountry(this.selectedCountry);
}

class SelectedCity extends SearchEvent {
  CityModel? selectedCity;
  SelectedCity(this.selectedCity);
}

class GetAllBusinessCategory extends SearchEvent {}

class GetAllCountry extends SearchEvent {
  int page;
  String search;
  GetAllCountry(this.page, {this.search = ''});
}

class GetAllCity extends SearchEvent {
  int page;
  int country_id;
  String search;
  GetAllCity(this.page, this.country_id, {this.search = ''});
}

class Searching extends SearchEvent {
  SearchBodyModel bodyModel;
  BuildContext context;
  Searching(this.bodyModel, this.context);
}

class likePost extends SearchEvent {
  BuildContext context;
  int PostId;
  likePost(this.context, this.PostId);
}

class unLikePost extends SearchEvent {
  BuildContext context;
  int PostId;
  unLikePost(this.context, this.PostId);
}

class getPostLikes extends SearchEvent {
  BuildContext context;
  int PostId;
  int Page;

  getPostLikes(this.context, this.PostId, this.Page);
}
