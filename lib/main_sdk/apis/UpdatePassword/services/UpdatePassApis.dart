import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/UpdatePassword/model/UpdatePassBody_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class UpdatePassApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> UpdatePassword(
      UpdatePassBodyModel body_model) async {
    return apiMethod(
      'account/update-password',
      httpEnum: HttpEnum.post,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      data: body_model.toJson(),
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
