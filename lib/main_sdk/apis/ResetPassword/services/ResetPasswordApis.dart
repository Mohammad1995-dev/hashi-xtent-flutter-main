import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class ResetPasswordApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> ResetPassword(String email) async {
    return apiMethod(
      'auth/request-password-reset',
      httpEnum: HttpEnum.post,
      data: {'email': email},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> ResetPasswordValidate(
      String code, String hash) async {
    return apiMethod(
      'auth/validate-reset-token',
      httpEnum: HttpEnum.post,
      data: {'code': code, 'hash': hash},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
