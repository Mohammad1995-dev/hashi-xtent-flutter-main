import 'dart:async';
import 'dart:convert';

import 'package:hashi/main_sdk/apis/user/model/user_model.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static LocalStorageService? _instance;
  static late final SharedPreferences _preferences;

  final String _lang = "lang";
  final String _recent = "recent";
  final String _login_type = "login_type";
  final String _user_token = "user_token";
  final String _user_model = "user_model";
  final String _FCM_token = "FCM_token";
  final String _pinned = "pinned";

  static Future<void> getInstance() async {
    _instance ??= LocalStorageService();
    _preferences = await SharedPreferences.getInstance();
  }

  String? get language => _preferences.getString(_lang);

  List<String>? get recentSearch => _preferences.getStringList(_recent);

  String? get loginType => _preferences.getString(_login_type);

  String? get token => _preferences.getString(_user_token);
  String? get FCMtoken => _preferences.getString(_FCM_token);
  int? get pinned => _preferences.getInt(_pinned);

  set language(String? value) {
    if (value == null) {
      _preferences.remove(_lang);
      return;
    }
    _preferences.setString(_lang, value);
  }

  set pinned(int? value) {
    if (value == null) {
      _preferences.remove(_pinned);
      return;
    }
    _preferences.setInt(_pinned, value);
  }

  set recentSearch(List<String>? value) {
    if (value == null) {
      _preferences.remove(_recent);
      return;
    }
    _preferences.setStringList(_recent, value);
  }

  set loginType(String? value) {
    if (value == null) {
      _preferences.remove(_login_type);
      return;
    }
    _preferences.setString(_login_type, value);
  }

  set token(String? value) {
    if (value == null) {
      _preferences.remove(_user_token);
      return;
    }
    _preferences.setString(_user_token, value);
  }

  set FCMtoken(String? value) {
    if (value == null) {
      _preferences.remove(_FCM_token);
      return;
    }
    _preferences.setString(_FCM_token, value);
  }

  logOut() {
    _preferences.remove(_user_token);
    _preferences.remove(_user_model);
  }

  FutureOr saveUserModel(UserModel model) {
    final json = model.toJson();
    _preferences.setString(_user_model, jsonEncode(json));
  }

  UserModel? loadUserModel() {
    final json = _preferences.getString(_user_model);
    if (json == null) return null;
    final map = jsonDecode(json);
    print(map);
    return UserModel.fromJson(map);
  }
}
