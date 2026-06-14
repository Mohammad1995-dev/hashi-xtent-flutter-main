import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class PrivacyAndTermsApi extends ApiModelIdentity {
  Future<String> getPrivacy() async {
    String res = "";
    await apiMethod(
      'sections/details/privacy-policy?view=WEB_VIEW',
      httpEnum: HttpEnum.get,
      parseJson: await (json) {
        res = json.toString();
      },
    );
    return res;
  }

  Future<String> getTerms() async {
    String res = "";
    await apiMethod(
      'sections/details/terms-conditions?view=WEB_VIEW',
      httpEnum: HttpEnum.get,
      parseJson: await (json) {
        res = json.toString();
      },
    );
    return res;
  }
}
