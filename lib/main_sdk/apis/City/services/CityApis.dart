import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class CityApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getCities(int page, int countryId,
      {String search = ''}) async {
    return apiMethod(
      'addresses/cities?page=' +
          page.toString() +
          '&country_id=' +
          countryId.toString() +
          '&search=' +
          search,
      httpEnum: HttpEnum.get,
      headers: {'locale': LocalStorageService().language},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
