import 'package:dio/dio.dart';
import 'package:hashi/local_storage/shared_prefernce_services.dart';
import 'package:hashi/main_sdk/apis/Payment/model/CreatePayment_body_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/UploadReceipt_body_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/message_model.dart';
import 'package:hashi/main_sdk/apis/core/models/common/result_class.dart';
import 'package:hashi/main_sdk/apis/core/servisec/identity/api_identity.dart';
import 'package:hashi/main_sdk/enum/http_enum.dart';

class PaymentApi extends ApiModelIdentity {
  Future<ResponseState<MessageModel>> getBanks() async {
    return apiMethod(
      'payments/banks',
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> createPayment(
      PaymentBodyModel bodyModel) async {
    return apiMethod(
      'payments/create',
      httpEnum: HttpEnum.post,
      data: bodyModel.toJson(),
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> createPaymentStripe() async {
    return apiMethod(
      'payments/create',
      httpEnum: HttpEnum.post,
      data: {'method': "credit_card",'package_id': "1"},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> checkPaymentStripe(String id) async {
    return apiMethod(
      'payments/check',
      httpEnum: HttpEnum.post,
      data: {'id': id},
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> UploadReceipt(
      UploadReceiptBodyModel bodyModel) async {
    FormData formData = FormData.fromMap(bodyModel.toJson());
    if (bodyModel.invoice != null) {
      formData.files.add(
        MapEntry(
          "invoice",
          await MultipartFile.fromFile(
            bodyModel.invoice!.path,
            filename:
                "invoice ${bodyModel.invoice!.path.toString().split(".").last}",
            //contentType: MediaType("image", "${bodyModel.avatar!.path.toString().split(".").last}")
          ),
        ),
      );
    }
    return apiMethod(
      'payments/invoice/upload',
      httpEnum: HttpEnum.post,
      headers: {'Authorization': LocalStorageService().token ?? ''},
      data: {'id': bodyModel.id},
      dataMedia: formData,
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getSubscriptionDetails() async {
    return apiMethod(
      'subscription/details',
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }

  Future<ResponseState<MessageModel>> getPayments() async {
    return apiMethod(
      'payments/list',
      httpEnum: HttpEnum.get,
      headers: {
        'Authorization': LocalStorageService().token ?? '',
        'locale': LocalStorageService().language ?? 'en'
      },
      parseJson: (json) => MessageModel.fromJson(json),
    );
  }
}
