import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Report/model/Report_Body_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class ReportApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getReport() async {
    return apiMethod(
      'contents/list/complaint-types',
      httpEnum: HttpEnum.get,
      headers: {'locale': LocalStorageService().language ?? 'en'},
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> Report(ReportBodyModel bodyModel) async {
    return apiMethod(
      'content/report',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {
        'locale': LocalStorageService().language ?? 'en',
        'Authorization': LocalStorageService().token ?? ''
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}


/**
 * {
           "status": true,
           "code": "200",
           "title": "operation accomplished successfully",
           "message": "The operation was successful",
           "data": {
                "content": [
                     {
                          "id": 3,
                          "title": "Just i don't like it",
                          "sub_title": null,
                          "published_at": "2023-11-04",
                          "short_description": null,
                          "long_description": null,
                          "image": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/600x450/content/empty.png",
                          "image_square": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/400x400/content/empty.png",
                          "categories": [],
                          "html": {
                               "short_description": null,
                               "long_description": null
                          },
                          "arr": {
                               "short_description": [],
                               "long_description": []
                          }
                     },
                     {
                          "id": 4,
                          "title": "It’s a spam",
                          "sub_title": null,
                          "published_at": "2023-11-03",
                          "short_description": null,
                          "long_description": null,
                          "image": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/600x450/content/empty.png",
                          "image_square": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/400x400/content/empty.png",
                          "categories": [],
                          "html": {
                               "short_description": null,
                               "long_description": null
                          },
                          "arr": {
                               "short_description": [],
                               "long_description": []
                          }
                     },
                     {
                          "id": 5,
                          "title": "Hate speech or symbols",
                          "sub_title": null,
                          "published_at": "2023-11-02",
                          "short_description": null,
                          "long_description": null,
                          "image": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/600x450/content/empty.png",
                          "image_square": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/400x400/content/empty.png",
                          "categories": [],
                          "html": {
                               "short_description": null,
                               "long_description": null
                          },
                          "arr": {
                               "short_description": [],
                               "long_description": []
                          }
                     },
                     {
                          "id": 6,
                          "title": "Something else",
                          "sub_title": null,
                          "published_at": "2023-11-01",
                          "short_description": null,
                          "long_description": null,
                          "image": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/600x450/content/empty.png",
                          "image_square": "https://hashi-xtent-staging.fra1.cdn.digitaloceanspaces.com/uploads/400x400/content/empty.png",
                          "categories": [],
                          "html": {
                               "short_description": null,
                               "long_description": null
                          },
                          "arr": {
                               "short_description": [],
                               "long_description": []
                          }
                     }
                ]
           },
           "errors": {}
      }
 */