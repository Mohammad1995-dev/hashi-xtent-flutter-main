import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class PackagesApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getPackages() async {
    return apiMethod(
      'packages/list',
      httpEnum: HttpEnum.get,
      headers: {'locale': LocalStorageService().language ?? 'en'},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
