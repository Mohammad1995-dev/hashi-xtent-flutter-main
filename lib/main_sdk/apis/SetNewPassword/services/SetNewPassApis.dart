import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/SetNewPassword/model/NewPassBody_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class SetNewPassApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> SetNewPassword(
      NewPassBody_model body_model) async {
    return apiMethod(
      'auth/new-password',
      httpEnum: HttpEnum.post,
      data: body_model.toJson(),
      headers: {'locale': LocalStorageService().language ?? 'en'},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
