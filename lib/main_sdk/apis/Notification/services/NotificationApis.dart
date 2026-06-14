import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class NotificationApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> SaveToken(
      {required String fcmToken, required String deviceType}) async {
    return apiMethod(
      'notifications/token',
      httpEnum: HttpEnum.post,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      data: {'fcm-token': fcmToken, 'device-type': deviceType},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getNotifications() async {
    return apiMethod(
      'notifications/list',
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      queryParameters: {'type': 'DATA'},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
