import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Story/models/CreateStoryBody_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class StoryApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> CreateStory(
      CreateMediaBodyModel bodyModel) async {
    return apiMethod(
      'story/create',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getStories(int userId, int page) async {
    return apiMethod(
      'story/list?user_id=' + userId.toString() + '&page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> RemoveStory(int storyId) async {
    return apiMethod(
      'story/delete',
      httpEnum: HttpEnum.post,
      data: {'id': storyId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> ViewedStory(int storyId) async {
    return apiMethod(
      'story/viewed',
      httpEnum: HttpEnum.post,
      data: {'id': storyId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getStoryViews(
      int storyId, int page) async {
    return apiMethod(
      'story/views?id=' + storyId.toString() + '&page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getStoriesFeed(int page) async {
    return apiMethod(
      'feed/stories',
      httpEnum: HttpEnum.get,
      queryParameters: {'page': page},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> CheckAddingStory() async {
    return apiMethod(
      'subscription/story/create/check',
      httpEnum: HttpEnum.get,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
