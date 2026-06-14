import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class CommentApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getComments(
      int contentId, int page) async {
    return apiMethod(
      'comment/list?content_id=' +
          contentId.toString() +
          '&page=' +
          page.toString(),
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> CreateComment(
      int contentId, String comment) async {
    return apiMethod(
      'comment/create',
      httpEnum: HttpEnum.post,
      data: {'content_id': contentId, 'comment': comment},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UpdateComment(
      int commentId, String comment) async {
    return apiMethod(
      'comment/update',
      httpEnum: HttpEnum.post,
      data: {'id': commentId, 'comment': comment},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> RemoveComment(int commentId) async {
    return apiMethod(
      'comment/delete',
      httpEnum: HttpEnum.post,
      data: {'id': commentId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> LikeComment(int commentId) async {
    return apiMethod(
      'comment/like',
      httpEnum: HttpEnum.post,
      data: {'id': commentId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UnlikeComment(int commentId) async {
    return apiMethod(
      'comment/unlike',
      httpEnum: HttpEnum.post,
      data: {'id': commentId},
      headers: {'Authorization': LocalStorageService().token ?? ''},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
