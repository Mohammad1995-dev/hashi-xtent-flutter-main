import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';

class SearchState {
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

  List<String>? listRecent;

  bool noCompanies;
  bool noReels;
  bool noPosts;

  List<UserModel>? Companies;
  List<MediaModel>? Reels;
  List<MediaModel>? Posts;

  bool? PostLikesLoading;
  List<UserModel>? PostLikes;
  PaginationModel? PostViewersPagination;

  SearchState({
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
    this.listRecent,
    this.noCompanies = true,
    this.noReels = true,
    this.noPosts = true,
    this.Companies = const [],
    this.Reels = const [],
    this.Posts = const [],
    this.PostLikesLoading = false,
    this.PostLikes = const [],
    this.PostViewersPagination = null,
  });

  SearchState copyWith({
    CategoryModel? selectedBusiness,
    CountryModel? selectedCountry,
    CityModel? selectedCity,
    List<CategoryModel>? categories,
    List<CityModel>? cities,
    List<CountryModel>? countries,
    bool? loadingCategories,
    bool? loadingCities,
    bool? loadingCountries,
    StateEnum? currentState,
    String? errorMessage,
    ErrorsInvalidFieldsModel? InvalidFields,
    List<String>? listRecent,
    bool? noCompanies,
    bool? noReels,
    bool? noPosts,
    List<UserModel>? Companies,
    List<MediaModel>? Reels,
    List<MediaModel>? Posts,
    bool? PostLikesLoading,
    List<UserModel>? PostLikes,
    PaginationModel? PostViewersPagination,
  }) {
    return SearchState(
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
      listRecent: listRecent ?? this.listRecent,
      noCompanies: noCompanies ?? this.noCompanies,
      noReels: noReels ?? this.noReels,
      noPosts: noPosts ?? this.noPosts,
      Companies: Companies ?? this.Companies,
      Reels: Reels ?? this.Reels,
      Posts: Posts ?? this.Posts,
      PostLikesLoading: PostLikesLoading ?? this.PostLikesLoading,
      PostLikes: PostLikes ?? this.PostLikes,
      PostViewersPagination:
          PostViewersPagination ?? this.PostViewersPagination,
    );
  }

  SearchState clear({
    required String selected,
  }) {
    if (selected == "selectedBusiness") {
      return SearchState(
        selectedBusiness: null,
        selectedCity: this.selectedCity,
        selectedCountry: this.selectedCountry,
        categories: this.categories,
        countries: this.countries,
        cities: this.cities,
        loadingCategories: this.loadingCategories,
        loadingCities: this.loadingCities,
        loadingCountries: this.loadingCountries,
        currentState: this.currentState,
        errorMessage: this.errorMessage,
        InvalidFields: this.InvalidFields,
        listRecent: this.listRecent,
        noCompanies: this.noCompanies,
        noReels: this.noReels,
        noPosts: this.noPosts,
        Companies: this.Companies,
        Reels: this.Reels,
        Posts: this.Posts,
        PostLikesLoading: this.PostLikesLoading,
        PostLikes: this.PostLikes,
        PostViewersPagination: this.PostViewersPagination,
      );
    }
    if (selected == "selectedCity") {
      return SearchState(
        selectedBusiness: this.selectedBusiness,
        selectedCity: null,
        selectedCountry: this.selectedCountry,
        categories: this.categories,
        countries: this.countries,
        cities: this.cities,
        loadingCategories: this.loadingCategories,
        loadingCities: this.loadingCities,
        loadingCountries: this.loadingCountries,
        currentState: this.currentState,
        errorMessage: this.errorMessage,
        InvalidFields: this.InvalidFields,
        listRecent: this.listRecent,
        noCompanies: this.noCompanies,
        noReels: this.noReels,
        noPosts: this.noPosts,
        Companies: this.Companies,
        Reels: this.Reels,
        Posts: this.Posts,
        PostLikesLoading: this.PostLikesLoading,
        PostLikes: this.PostLikes,
        PostViewersPagination: this.PostViewersPagination,
      );
    }
    if (selected == "selectedCountry") {
      return SearchState(
        selectedBusiness: this.selectedBusiness,
        selectedCity: this.selectedCity,
        selectedCountry: null,
        categories: this.categories,
        countries: this.countries,
        cities: this.cities,
        loadingCategories: this.loadingCategories,
        loadingCities: this.loadingCities,
        loadingCountries: this.loadingCountries,
        currentState: this.currentState,
        errorMessage: this.errorMessage,
        InvalidFields: this.InvalidFields,
        listRecent: this.listRecent,
        noCompanies: this.noCompanies,
        noReels: this.noReels,
        noPosts: this.noPosts,
        Companies: this.Companies,
        Reels: this.Reels,
        Posts: this.Posts,
        PostLikesLoading: this.PostLikesLoading,
        PostLikes: this.PostLikes,
        PostViewersPagination: this.PostViewersPagination,
      );
    }
    if (selected == "listRecent") {
      return SearchState(
        selectedBusiness: this.selectedBusiness,
        selectedCity: this.selectedCity,
        selectedCountry: this.selectedCountry,
        categories: this.categories,
        countries: this.countries,
        cities: this.cities,
        loadingCategories: this.loadingCategories,
        loadingCities: this.loadingCities,
        loadingCountries: this.loadingCountries,
        currentState: this.currentState,
        errorMessage: this.errorMessage,
        InvalidFields: this.InvalidFields,
        listRecent: null,
        noCompanies: this.noCompanies,
        noReels: this.noReels,
        noPosts: this.noPosts,
        Companies: this.Companies,
        Reels: this.Reels,
        Posts: this.Posts,
        PostLikesLoading: this.PostLikesLoading,
        PostLikes: this.PostLikes,
        PostViewersPagination: this.PostViewersPagination,
      );
    }
    return SearchState(
      selectedBusiness: selectedBusiness ?? this.selectedBusiness,
      selectedCity: selectedCity ?? this.selectedCity,
      selectedCountry: selectedCountry ?? this.selectedCountry,
      categories: this.categories,
      countries: this.countries,
      cities: this.cities,
      loadingCategories: this.loadingCategories,
      loadingCities: this.loadingCities,
      loadingCountries: this.loadingCountries,
      currentState: this.currentState,
      errorMessage: this.errorMessage,
      InvalidFields: this.InvalidFields,
      listRecent: listRecent ?? this.listRecent,
      noCompanies: this.noCompanies,
      noReels: this.noReels,
      noPosts: this.noPosts,
      Companies: this.Companies,
      Reels: this.Reels,
      Posts: this.Posts,
      PostLikesLoading: this.PostLikesLoading,
      PostLikes: this.PostLikes,
      PostViewersPagination: this.PostViewersPagination,
    );
  }
}
