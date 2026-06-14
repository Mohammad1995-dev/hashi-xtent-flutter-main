import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/ContactUs/model/ContactUs_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class ContactUsApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> ContactUs(
      ContactUsBodyModel bodyModel) async {
    return apiMethod(
      'contact-us/request',
      httpEnum: HttpEnum.post,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      data: bodyModel.toJson(),
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
