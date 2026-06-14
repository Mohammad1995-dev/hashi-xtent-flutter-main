import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/City/models/City_model.dart';
import 'package:hashi/main_sdk/apis/Country/models/Country_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/Story_model.dart';
import 'package:hashi/main_sdk/apis/user/model/link_model.dart';
import 'package:hashi/main_sdk/apis/user/model/period_model.dart';

class UserModel {
  int? id;
  String? type;
  String? email;
  String? phone_number;
  String? name;
  String? locale;
  String? avatar;
  String? cover;
  String? created_at;
  String? sys_status;
  String? bio;
  String? overview;
  String? lat;
  String? lng;
  CityModel? city;
  CountryModel? country;
  CategoryModel? category;
  List<PeriodModel>? periods;
  List<LinkModel>? links;
  String? address;
  int? story_count;
  String? share_url;
  String? has_password;
  bool? following;
  int? followers_count;
  int? following_count;
  List<MediaModel>? stories;
  UserModel({
    this.id,
    this.type,
    this.email,
    this.phone_number,
    this.name,
    this.locale,
    this.avatar,
    this.cover,
    this.created_at,
    this.sys_status,
    this.bio,
    this.overview,
    this.lat,
    this.lng,
    this.city,
    this.country,
    this.periods,
    this.links,
    this.category,
    this.address,
    this.story_count,
    this.share_url,
    this.has_password,
    this.following,
    this.followers_count,
    this.following_count,
    this.stories,
  });

  UserModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    type = json['type'];
    email = json['email'];
    phone_number = json['phone_number'];
    name = json['name'];
    locale = json['locale'];
    avatar = json['avatar'];
    cover = json['cover'];
    created_at = json['created_at'];
    sys_status = json['sys_status'];
    bio = json['bio'];
    overview = json['overview'];
    lat = json['lat'];
    lng = json['lng'];
    if (json['city'] != null) city = CityModel.fromJson(json['city']);
    if (json['country'] != null)
      country = CountryModel.fromJson(json['country']);
    if (json['category'] != null)
      category = CategoryModel.fromJson(json['category']);
    if (json['links'] != null) {
      links = [];

      for (var i = 0; i < json['links'].length; i++) {
        links!.add(LinkModel.fromJson(json['links'][i]));
      }
    }
    if (json['periods'] != null) {
      periods = [];
      for (var i = 0; i < json['periods'].length; i++) {
        periods!.add(PeriodModel.fromJson(json['periods'][i]));
      }
    }
    address = json['address'];
    story_count = json['story_count'];
    share_url = json['share_url'];
    has_password = json['has_password'];
    following = json['following'];
    followers_count = json['followers_count'];
    following_count = json['following_count'];

    if (json['stories'] != null) {
      stories = [];
      for (var i = 0; i < json['stories'].length; i++) {
        stories!.add(MediaModel.fromJson(json['stories'][i]));
      }
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id!;
    data["type"] = type!;
    data["email"] = email!;
    data["phone_number"] = phone_number ?? '';
    data["name"] = name!;
    data["locale"] = locale!;
    data["avatar"] = avatar!;
    data["cover"] = cover;
    data["created_at"] = created_at;
    data["sys_status"] = sys_status;
    data["bio"] = bio;
    data["overview"] = overview;
    data["lat"] = lat;
    data["lng"] = lng;
    data["city"] = city == null ? null : city!.toJson();
    data["country"] = country == null ? null : country!.toJson();
    data["category"] = category == null ? null : category!.toJson();

    if (links == null) {
      data["links"] = null;
    } else {
      List<Map<String, dynamic>> linkList = [];
      for (var i = 0; i < links!.length; i++) {
        linkList.add(links![i].toJson());
      }
      data["links"] = linkList;
    }

    if (periods == null) {
      data["periods"] = null;
    } else {
      List<Map<String, dynamic>> periodList = [];
      for (var i = 0; i < periods!.length; i++) {
        periodList.add(periods![i].toJson());
      }
      data["periods"] = periodList;
    }

    data["address"] = address;
    data["story_count"] = story_count;
    data["share_url"] = share_url;
    data["has_password"] = has_password;
    data["following"] = following;
    data["followers_count"] = followers_count;
    data["following_count"] = following_count;
    if (stories == null) {
      data["stories"] = null;
    } else {
      List<Map<String, dynamic>> storiesList = [];
      for (var i = 0; i < stories!.length; i++) {
        storiesList.add(stories![i].toJson());
      }
      data["stories"] = storiesList;
    }
    return data;
  }
}
