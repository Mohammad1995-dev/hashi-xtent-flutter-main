import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class SignInApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> SignIn(
      String email, String password) async {
    return apiMethod(
      'auth/signin',
      httpEnum: HttpEnum.post,
      headers: {'locale': LocalStorageService().language ?? 'en'},
      data: {'email': email, 'password': password},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
