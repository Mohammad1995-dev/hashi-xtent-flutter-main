import 'dart:io';

class UploadReceiptBodyModel {
  int? id;
  File? invoice;
  UploadReceiptBodyModel({
    this.id,
    this.invoice,
  });

  UploadReceiptBodyModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    invoice = json['invoice'];
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["invoice"] = invoice;
    return data;
  }
}
