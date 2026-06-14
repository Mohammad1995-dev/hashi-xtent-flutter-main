import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Search/model/Search_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class SearchApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> search(SearchBodyModel bodyModel) async {
    return apiMethod(
      'feed/search',
      httpEnum: HttpEnum.post,
      headers: {
        'locale': LocalStorageService().language ?? 'en',
        'Authorization': LocalStorageService().token ?? ''
      },
      data: bodyModel.toJson(),
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
