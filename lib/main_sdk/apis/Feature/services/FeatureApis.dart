import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class FeatureApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getFeatures() async {
    return apiMethod(
      'sections/bulk-details',
      httpEnum: HttpEnum.post,
      headers: {'locale': LocalStorageService().language ?? 'en'},
      queryParameters: {
        'tag[0]': 'personal_features',
        'tag[1]': 'business_features'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
