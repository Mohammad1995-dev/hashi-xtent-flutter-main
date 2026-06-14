import 'package:hashi/main_sdk/apis/Packages/model/Package_model.dart';
import 'package:hashi/main_sdk/apis/Payment/model/Bank_model.dart';
import 'package:intl/intl.dart';

class PaymentInfoModel {
  int? id;
  String? method;
  String? code;
  int? bank_id;
  int? package_id;
  int? package_price;
  int? package_period;
  String? vat_code;
  String? vat_percent;
  String? vat;
  String? currency_code;
  String? currency_symbol;
  int? total;
  String? transaction_id;
  String? transaction_hash;
  String? transaction_invoice_url;
  String? sys_status;
  String? type;
  String? created_at;
  BankModel? bank;
  PackageModel? package;
  PaymentInfoModel(
      {this.id,
      this.method,
      this.code,
      this.bank_id,
      this.package_id,
      this.package_price,
      this.package_period,
      this.vat_code,
      this.vat_percent,
      this.vat,
      this.currency_code,
      this.currency_symbol,
      this.total,
      this.transaction_id,
      this.transaction_hash,
      this.transaction_invoice_url,
      this.sys_status,
      this.type,
      this.created_at,
      this.bank,
      this.package});

  PaymentInfoModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    method = json['method'];
    code = json['code'];
    bank_id = json['bank_id'];
    package_id = json['package_id'];
    package_price = json['package_price'];
    package_period = json['package_period'];
    vat_code = json['vat_code'];
    vat = json['vat'];
    currency_code = json['currency_code'];
    currency_symbol = json['currency_symbol'];
    total = json['total'];
    transaction_id = json['transaction_id'];
    transaction_hash = json['transaction_hash'];
    transaction_invoice_url = json['transaction_invoice_url'];
    sys_status = json['sys_status'];
    type = json['type'];
    if (json['created_at'] != null) {
      final DateTime now = DateTime.parse(json['created_at']);
      final DateFormat formatter = DateFormat('yyyy-MM-dd');
      final String formatted = formatter.format(now);
      created_at = formatted;
    }
    bank = json['bank'] == null ? null : BankModel.fromJson(json['bank']);
    package =
        json['package'] == null ? null : PackageModel.fromJson(json['package']);
  }
  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data["id"] = id;
    data["method"] = method;
    data["code"] = code;
    data["bank_id"] = bank_id;
    data["package_id"] = package_id;
    data["package_price"] = package_price;
    data["package_period"] = package_period;
    data["vat_code"] = vat_code;
    data["vat"] = vat;
    data["currency_code"] = currency_code;
    data["currency_symbol"] = currency_symbol;
    data["total"] = total;
    data["transaction_id"] = transaction_id;
    data["transaction_hash"] = transaction_hash;
    data["transaction_invoice_url"] = transaction_invoice_url;
    data["sys_status"] = sys_status;
    data["type"] = type;
    data["created_at"] = created_at;
    data["bank"] = bank == null ? null : bank!.toJson();
    data["package"] = package == null ? null : package!.toJson();
    return data;
  }
}
