class QuotationProductModel {
  bool? success;
  String? message;
  List<QuotationProduct>? result;

  QuotationProductModel({this.success, this.message, this.result});

  QuotationProductModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['result'] != null) {
      result = <QuotationProduct>[];
      json['result'].forEach((v) {
        result!.add(QuotationProduct.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class QuotationProduct {
  String? productId;
  String? productName;
  String? productCode;

  QuotationProduct({this.productId, this.productName, this.productCode});

  QuotationProduct.fromJson(Map<String, dynamic> json) {
    productId = json['product_id'];
    productName = json['product_name'];
    productCode = json['product_code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_id'] = productId;
    data['product_name'] = productName;
    data['product_code'] = productCode;
    return data;
  }
}

/// One line added by the user before submitting (same keys the Kotlin app sent through Gson).
class QuotationItem {
  String productName;
  String productId;
  String qty;
  String discount;

  QuotationItem({required this.productName, required this.productId, required this.qty, required this.discount});

  Map<String, dynamic> toJson() {
    return {"productName": productName, "productId": productId, "qty": qty, "discount": discount};
  }
}
