import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/SignUp/model/SignUp_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class SignUpApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> SignUpRequest(
      SignUpBodyModel bodyModel) async {
    return apiMethod(
      'auth/signup-request',
      httpEnum: HttpEnum.post,
      headers: {'locale': LocalStorageService().language ?? 'en'},
      data: bodyModel.toJson(),
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> SignUpConfirm(
      String hash, String Code) async {
    return apiMethod(
      'auth/signup-confirm',
      httpEnum: HttpEnum.post,
      data: {'hash': hash, 'code': Code},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
