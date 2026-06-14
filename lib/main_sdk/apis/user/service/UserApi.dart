import 'package:dio/dio.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/apis/user/model/profile_model.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class UserApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> UpdateLocale() async {
    return apiMethod(
      'account/update-locale',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: {'locale': LocalStorageService().language ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> LoadUserData(int UserId) async {
    return apiMethod(
      'account/load',
      httpEnum: HttpEnum.get,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: {'locale': LocalStorageService().language ?? ''},
      queryParameters: {'id': UserId},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UpdateProfile(
      ProfileModel bodyModel) async {
    FormData formData = FormData.fromMap(bodyModel.toJson());
    if (bodyModel.avatar != null) {
      formData.files.add(
        MapEntry(
          "avatar",
          await MultipartFile.fromFile(
            bodyModel.avatar!.path,
            filename:
                "avatar ${bodyModel.avatar!.path.toString().split(".").last}",
            //contentType: MediaType("image", "${bodyModel.avatar!.path.toString().split(".").last}")
          ),
        ),
      );
    }
    if (bodyModel.cover != null) {
      formData.files.add(
        MapEntry(
          "cover",
          await MultipartFile.fromFile(
            bodyModel.cover!.path,
            filename:
                "cover ${bodyModel.cover!.path.toString().split(".").last}",
            //contentType: MediaType("image", "${bodyModel.cover!.path.toString().split(".").last}")
          ),
        ),
      );
    }
    return apiMethod(
      'account/update',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      //data: bodyModel.toJson(),
      dataMedia: formData,
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> ChangeEmailConfirm(
      String hash, String Code) async {
    return apiMethod(
      'account/change-email/confirm',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: {'hash': hash, 'code': Code},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
