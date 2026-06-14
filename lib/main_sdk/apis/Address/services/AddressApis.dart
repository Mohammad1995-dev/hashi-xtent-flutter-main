import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Address/model/Address_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class AddressApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> UpdateAddress(
      AddressModel addressModel) async {
    return apiMethod(
      'account/update-address',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: addressModel.toJson(),
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
