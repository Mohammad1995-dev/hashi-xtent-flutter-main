import 'package:flutter/material.dart';
import 'package:hashi/main_sdk/apis/Category/models/Category_model.dart';
import 'package:hashi/main_sdk/apis/user/model/profile_model.dart';

abstract class ProfileInfoEvent {
  const ProfileInfoEvent();
}

class SelectBuisness extends ProfileInfoEvent {
  CategoryModel? selectedBusiness;
  SelectBuisness(this.selectedBusiness);
}

class GetAllBusinessCategory extends ProfileInfoEvent {}

class UpdateProfile extends ProfileInfoEvent {
  ProfileModel profileModel;
  BuildContext context;
  UpdateProfile(this.profileModel, this.context);
}
