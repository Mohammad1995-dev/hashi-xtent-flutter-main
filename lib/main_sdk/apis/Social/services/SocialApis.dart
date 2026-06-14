import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Social/models/SocialBody_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class SocialApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> SocialRequest(
      SocialBodyModel bodyModel) async {
    return apiMethod(
      'auth/social-auth',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {'locale': LocalStorageService().language ?? 'en'},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
