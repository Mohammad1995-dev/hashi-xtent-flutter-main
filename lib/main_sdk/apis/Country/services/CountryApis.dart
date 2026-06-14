import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class CountryApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getCountries(int page,
      {String search = ''}) async {
    return apiMethod(
      'addresses/countries?page=' + page.toString() + '&search=' + search,
      httpEnum: HttpEnum.get,
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
