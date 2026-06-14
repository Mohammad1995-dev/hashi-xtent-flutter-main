import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/Category/services/CategoryApis.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/City/services/CityApis.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Country/services/CountryApis.dart';
import 'package:hashi/main_sdk/apis/Post/services/PostApis.dart';
import 'package:hashi/main_sdk/apis/Search/services/SearchApis.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/models/errors/ErrorsInvalidFieldsModel.dart';
import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:hashi/main_sdk/constants/paginationModel.dart';
import 'package:hashi/main_sdk/enum/state_enum.dart';
import 'package:hashi/ui/Pages/Search/bloc/search_event.dart';
import 'package:hashi/ui/Pages/Search/bloc/search_state.dart';
import 'package:path_provider/path_provider.dart';

class SearchBloc extends Bloc<SearchEvent, SearchState> {
  SearchBloc() : super(SearchState()) {
    on<ListRecentEvent>(_listRecentEvent);
    on<NoCompaniesEvent>(_noCompaniesEvent);
    on<NoReelsEvent>(_noReelsEvent);
    on<NoPostsEvent>(_noPostsEvent);

    on<ClearBusinessEvent>(_clearBusinessEvent);
    on<ClearCountryEvent>(_clearCountryEvent);
    on<ClearCityEvent>(_clearCityEvent);
    on<ClearListRecentEvent>(_clearListRecentEvent);

    on<SelectBuisness>(_selectBuisnessEvent);
    on<SelectedCountry>(_selectCountryEvent);
    on<SelectedCity>(_selectCityEvent);
    on<GetAllBusinessCategory>(_getAllBusinessCategoryEvent);
    on<GetAllCountry>(_getAllCountryEvent);
    on<GetAllCity>(_getAllCityEvent);

    on<Searching>(_searchingEvent);

    on<likePost>(_likePost);
    on<unLikePost>(_unLikePost);
    on<getPostLikes>(_getPostLikes);
  }

  void _listRecentEvent(ListRecentEvent event, Emitter<SearchState> emit) {
    print("listRecent is ${event.listRecent}");
    emit(state.copyWith(listRecent: event.listRecent));
  }

  void _noCompaniesEvent(NoCompaniesEvent event, Emitter<SearchState> emit) {
    print("noCompanies is ${event.noCompanies}");
    emit(state.copyWith(noCompanies: event.noCompanies));
  }

  void _noReelsEvent(NoReelsEvent event, Emitter<SearchState> emit) {
    print("noReels is ${event.noReels}");
    emit(state.copyWith(noReels: event.noReels));
  }

  void _noPostsEvent(NoPostsEvent event, Emitter<SearchState> emit) {
    print("noPosts is ${event.noPosts}");
    emit(state.copyWith(noPosts: event.noPosts));
  }

  void _clearBusinessEvent(
      ClearBusinessEvent event, Emitter<SearchState> emit) {
    emit(state.clear(selected: "selectedBusiness"));
  }

  void _clearCountryEvent(ClearCountryEvent event, Emitter<SearchState> emit) {
    emit(state.clear(selected: "selectedCountry"));
  }

  void _clearCityEvent(ClearCityEvent event, Emitter<SearchState> emit) {
    emit(state.clear(selected: "selectedCity"));
  }

  void _clearListRecentEvent(
      ClearListRecentEvent event, Emitter<SearchState> emit) {
    emit(state.clear(selected: "listRecent"));
  }

  void _selectBuisnessEvent(
      SelectBuisness event, Emitter<SearchState> emit) async {
    print("selectedBusiness is ${event.selectedBusiness}");
    emit(state.copyWith(selectedBusiness: event.selectedBusiness));
  }

  void _selectCountryEvent(
      SelectedCountry event, Emitter<SearchState> emit) async {
    print("selectedCountry is ${event.selectedCountry}");
    emit(state.copyWith(selectedCountry: event.selectedCountry, cities: []));
  }

  void _selectCityEvent(SelectedCity event, Emitter<SearchState> emit) async {
    print("selectedCity is ${event.selectedCity}");
    emit(state.copyWith(selectedCity: event.selectedCity));
  }

  void _getAllBusinessCategoryEvent(
      GetAllBusinessCategory event, Emitter<SearchState> emit) async {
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
      GetAllCountry event, Emitter<SearchState> emit) async {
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

  void _getAllCityEvent(GetAllCity event, Emitter<SearchState> emit) async {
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

  void _searchingEvent(Searching event, Emitter<SearchState> emit) async {
    emit(state.copyWith(currentState: StateEnum.loading));
    ResponseState<MessageModel> _response =
        await SearchApi().search(event.bodyModel);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel>? companies = [];
        List<MediaModel>? reels = [];
        List<MediaModel>? posts = [];
        for (var i = 0; i < _res.data.data['users'].length; i++) {
          print(_res.data.data['users'][i]);
          companies.add(UserModel.fromJson(_res.data.data['users'][i]));
        }
        for (var i = 0; i < _res.data.data['reels'].length; i++) {
          print(_res.data.data['reels'][i]);
          reels.add(MediaModel.fromJson(_res.data.data['reels'][i]));
        }
        for (var i = 0; i < _res.data.data['posts'].length; i++) {
          print(_res.data.data['posts'][i]);
          for (var i = 0; i < _res.data.data['posts'].length; i++) {
            MediaModel media = MediaModel.fromJson(_res.data.data['posts'][i]);
            if (media.attachments != null && media.attachments!.length > 0) {
              for (var j = 0; j < media.attachments!.length; j++) {
                if (media.attachments![j].type == "VIDEO") {
                  media.attachments![j].width = 225;
                  media.attachments![j].height = 310;
                  /*media.attachments![j].preview = getNewPreview(
                    media.attachments![j].preview!,
                    double.parse(media.attachments![j].width.toString()),
                    double.parse(media.attachments![j].height.toString()));
                await getImage(url: media.attachments![j].preview!);*/
                }
                double mdw = MediaQuery.of(event.context).size.width;
                media.attachments![j].height =
                    (double.parse(media.attachments![j].height.toString()) *
                            (mdw - 28)) /
                        double.parse(media.attachments![j].width.toString());
              }
            }

            posts.add(media);
          }
        }
        emit(state.copyWith(
          currentState: StateEnum.start,
          Companies: companies,
          Reels: reels,
          Posts: posts,
          noCompanies: companies.isEmpty,
          noReels: reels.isEmpty,
          noPosts: posts.isEmpty,
        ));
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

  Future _likePost(likePost event, Emitter<SearchState> emit) async {
    state.Posts!.firstWhere((element) => element.id == event.PostId).liked =
        true;
    emit(state.copyWith(Posts: state.Posts));
    ResponseState<MessageModel> _response =
        await PostApi().LikePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        /*state.Posts.firstWhere((element) => element.id == event.PostId).liked =
            true;
        */
        MediaModel post = MediaModel.fromJson(_res.data.data['post']);
        if (post.attachments != null && post.attachments!.length > 0) {
          for (var j = 0; j < post.attachments!.length; j++) {
            if (post.attachments![j].type == "VIDEO") {
              post.attachments![j].width = 225;
              post.attachments![j].height = 310;
            }
            double mdw = MediaQuery.of(event.context).size.width;
            post.attachments![j].height =
                (double.parse(post.attachments![j].height.toString()) *
                        (mdw - 28)) /
                    double.parse(post.attachments![j].width.toString());
          }
        }

        MediaModel old =
            state.Posts!.firstWhere((element) => element.id == event.PostId);
        int index = state.Posts!.indexOf(old);
        state.Posts![index] = post;

        emit(state.copyWith(Posts: state.Posts));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  Future _unLikePost(unLikePost event, Emitter<SearchState> emit) async {
    state.Posts!.firstWhere((element) => element.id == event.PostId).liked =
        false;
    emit(state.copyWith(Posts: state.Posts));
    ResponseState<MessageModel> _response =
        await PostApi().UnlikePost(event.PostId);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        state.Posts!.firstWhere((element) => element.id == event.PostId).liked =
            false;

        MediaModel post = MediaModel.fromJson(_res.data.data['post']);
        if (post.attachments != null && post.attachments!.length > 0) {
          for (var j = 0; j < post.attachments!.length; j++) {
            if (post.attachments![j].type == "VIDEO") {
              post.attachments![j].width = 225;
              post.attachments![j].height = 310;
            }
            double mdw = MediaQuery.of(event.context).size.width;
            post.attachments![j].height =
                (double.parse(post.attachments![j].height.toString()) *
                        (mdw - 28)) /
                    double.parse(post.attachments![j].width.toString());
          }
        }

        MediaModel old =
            state.Posts!.firstWhere((element) => element.id == event.PostId);
        int index = state.Posts!.indexOf(old);
        state.Posts![index] = post;

        emit(state.copyWith(Posts: state.Posts));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
    }
  }

  Future _getPostLikes(getPostLikes event, Emitter<SearchState> emit) async {
    emit(state.copyWith(
      PostLikesLoading: true,
    ));
    ResponseState<MessageModel> _response =
        await PostApi().getPostLikes(event.PostId, event.Page);
    if (_response is SuccessState) {
      SuccessState<MessageModel> _res = _response as SuccessState<MessageModel>;
      if (_res.data.status) {
        List<UserModel> PostLikes = [];
        for (var i = 0; i < _res.data.data['list'].length; i++) {
          print(_res.data.data['list'][i]);
          PostLikes.add(UserModel.fromJson(_res.data.data['list'][i]));
        }
        PaginationModel PostViewersPagination =
            PaginationModel.fromJson(_res.data.data['pagination']);

        emit(state.copyWith(
          PostLikes: PostLikes,
          PostViewersPagination: PostViewersPagination,
          PostLikesLoading: false,
        ));
      } else {
        emit(state.copyWith(
            errorMessage: _res.data.message, currentState: StateEnum.start));
        Fluttertoast.showToast(msg: _res.data.message);
        Navigator.of(event.context).pop();
      }
    } else if (_response is ErrorState) {
      ErrorState<MessageModel> _res = _response as ErrorState<MessageModel>;
      Fluttertoast.showToast(msg: _res.errorMessage.error!.message);
      Navigator.of(event.context).pop();
    }
  }
}

Future<File> getImage({required String url}) async {
  /// Get Image from server
  final Response res = await Dio().get<List<int>>(
    url,
    options: Options(
      responseType: ResponseType.bytes,
    ),
  );

  /// Get App local storage
  final Directory appDir = await getApplicationDocumentsDirectory();

  /// Generate Image Name
  final String imageName = url.split('/').last;

  /// Create Empty File in app dir & fill with new image
  final File file = File(appDir.path + imageName);

  file.writeAsBytesSync(res.data as List<int>);

  return file;
}
