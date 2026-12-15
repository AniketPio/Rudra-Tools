class QuotationModel {
  bool? success;
  String? message;
  List<Quotations>? quotations;

  QuotationModel({this.success, this.message, this.quotations});

  QuotationModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['quotations'] != null) {
      quotations = <Quotations>[];
      json['quotations'].forEach((v) {
        quotations!.add(Quotations.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (quotations != null) {
      data['quotations'] = quotations!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Quotations {
  String? quotationMasterId;
  String? quotationMasterCustomer;
  String? quotationMasterDate;

  Quotations({this.quotationMasterId, this.quotationMasterCustomer, this.quotationMasterDate});

  Quotations.fromJson(Map<String, dynamic> json) {
    quotationMasterId = json['quotation_master_id'];
    quotationMasterCustomer = json['quotation_master_customer'];
    quotationMasterDate = json['quotation_master_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['quotation_master_id'] = quotationMasterId;
    data['quotation_master_customer'] = quotationMasterCustomer;
    data['quotation_master_date'] = quotationMasterDate;
    return data;
  }
}
