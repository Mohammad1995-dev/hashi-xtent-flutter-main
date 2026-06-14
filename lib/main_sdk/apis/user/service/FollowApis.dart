import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class FollowApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> Follow(int userId) async {
    return apiMethod(
      'account/follow',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: {'id': userId},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> GetFollowers(int userId) async {
    return apiMethod(
      'account/followers',
      httpEnum: HttpEnum.get,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      queryParameters: {'id': userId},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> GetFollowing(int userId) async {
    return apiMethod(
      'account/following',
      httpEnum: HttpEnum.get,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      queryParameters: {'id': userId},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UnFollow(int userId) async {
    return apiMethod(
      'account/unfollow',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: {'id': userId},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
