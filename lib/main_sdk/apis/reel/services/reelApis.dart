import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Post/model/UpdatePostBody_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/CreateStoryBody_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class ReelApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> CreateReel(
      CreateMediaBodyModel bodyModel) async {
    return apiMethod(
      'reel/create',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getAllReels(int page) async {
    return apiMethod(
      'feed/reels?page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getReelsByUser(
      int userId, int page) async {
    return apiMethod(
      'reel/list?user_id=' + userId.toString() + '&page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> ViewedReel(int reelId) async {
    return apiMethod(
      'reel/viewed',
      httpEnum: HttpEnum.post,
      data: {'id': reelId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getReelViews(int reelId, int page) async {
    return apiMethod(
      'reel/views?id=' + reelId.toString() + '&page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UpdateReel(
      UpdatePostBody_model bodyModel) async {
    return apiMethod(
      'reel/update',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> DeleteReel(int id) async {
    return apiMethod(
      'reel/delete',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> GetReels(int userId, int page) async {
    return apiMethod(
      'reel/list',
      httpEnum: HttpEnum.get,
      queryParameters: {'user_id': userId, 'page': page},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> LikeReel(int id) async {
    return apiMethod(
      'reel/like',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UnlikeReel(int id) async {
    return apiMethod(
      'reel/unlike',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getReelLikes(
      int storyId, int page) async {
    return apiMethod(
      'reel/likes',
      httpEnum: HttpEnum.get,
      queryParameters: {'id': storyId.toString(), 'page': page.toString()},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> GetReelsFeed(int page) async {
    return apiMethod(
      'feed/reels',
      httpEnum: HttpEnum.get,
      queryParameters: {'page': page},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> CheckAddingReel() async {
    return apiMethod(
      'subscription/reel/create/check',
      httpEnum: HttpEnum.get,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
