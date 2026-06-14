import 'dart:io';

import 'package:hashi/main_sdk/apis/user/model/link_model.dart';
import 'package:hashi/main_sdk/apis/user/model/period_model.dart';

class ProfileModel {
  String? name;
  String? email;
  String? phone_number;
  int? category_id;
  String? bio;
  String? overview;
  List<PeriodModel>? periods;
  List<LinkModel>? links;
  File? avatar;
  File? cover;

  ProfileModel({
    this.name,
    this.email,
    this.phone_number,
    this.category_id,
    this.bio,
    this.overview,
    this.periods = const [],
    this.links = const [],
    this.avatar,
    this.cover,
  });

  ProfileModel.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    email = json['email'];
    phone_number = json['phone_number'];
    category_id = json['category_id'];
    bio = json['bio'];
    overview = json['overview'];
    for (var i = 0; i < json['periods'].length; i++) {
      periods!.add(PeriodModel.fromJson(json['periods'][i]));
    }
    for (var i = 0; i < json['links'].length; i++) {
      links!.add(LinkModel.fromJson(json['links'][i]));
    }
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["name"] = name!;
    data["email"] = email!;
    data["phone_number"] = phone_number!;
    data["category_id"] = category_id ?? null;
    data["bio"] = bio;
    data["overview"] = overview;
    List<Map<String, dynamic>> periodsList = [];
    for (var i = 0; i < periods!.length; i++) {
      periodsList.add(periods![i].toJson());
    }
    data["periods"] = periodsList;
    List<Map<String, dynamic>> linksList = [];
    for (var i = 0; i < links!.length; i++) {
      linksList.add(links![i].toJson());
    }
    data["links"] = linksList;
    return data;
  }
}
