import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Post/model/UpdatePostBody_model.dart';
import 'package:hashi/main_sdk/apis/Story/models/CreateStoryBody_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class PostApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> CreatePost(
      CreateMediaBodyModel bodyModel) async {
    return apiMethod(
      'post/create',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UpdatePost(
      UpdatePostBody_model bodyModel) async {
    return apiMethod(
      'post/update',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> DeletePost(int id) async {
    return apiMethod(
      'post/delete',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> GetPosts(int userId, int page) async {
    return apiMethod(
      'post/list',
      httpEnum: HttpEnum.get,
      queryParameters: {'user_id': userId, 'page': page},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> GetGallery(int userId, int page) async {
    return apiMethod(
      'post/gallary',
      httpEnum: HttpEnum.get,
      queryParameters: {'user_id': userId, 'page': page},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> LikePost(int id) async {
    return apiMethod(
      'post/like',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UnlikePost(int id) async {
    return apiMethod(
      'post/unlike',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getPostLikes(
      int storyId, int page) async {
    return apiMethod(
      'post/likes',
      httpEnum: HttpEnum.get,
      queryParameters: {'id': storyId.toString(), 'page': page.toString()},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getPosts(int userId, int page) async {
    return apiMethod(
      'post/list?user_id=' + userId.toString() + '&page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getPostDetails(int postId) async {
    return apiMethod(
      'post/details?id=' + postId.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> ViewedPost(int postId) async {
    return apiMethod(
      'post/viewed',
      httpEnum: HttpEnum.post,
      data: {'id': postId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getPostViews(int postId, int page) async {
    return apiMethod(
      'post/views?id=' + postId.toString() + '&page=' + page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getMentionsList(
      int page, String search) async {
    return apiMethod(
      'data/users',
      httpEnum: HttpEnum.get,
      queryParameters: {'page': page, 'search': search},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getPostsFeed(int page) async {
    return apiMethod(
      'feed/posts',
      httpEnum: HttpEnum.get,
      queryParameters: {'page': page},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getSponsoredContent(int page) async {
    return apiMethod(
      'contents/list/sponsored-content',
      httpEnum: HttpEnum.get,
      queryParameters: {'page': page},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> CheckAddingPost() async {
    return apiMethod(
      'subscription/post/create/check',
      httpEnum: HttpEnum.get,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
