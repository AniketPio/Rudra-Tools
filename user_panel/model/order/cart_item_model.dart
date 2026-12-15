class CartItemsModel {
  bool? success;
  String? message;
  List<Result>? result;

  CartItemsModel({this.success, this.message, this.result});

  CartItemsModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['result'] != null) {
      result = <Result>[];
      json['result'].forEach((v) {
        result!.add(Result.fromJson(v));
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

class Result {
  String? orderDet;
  String? productId;
  String? productName;
  String? productRate;
  String? orderWeight;
  String? orderQty;

  Result({this.orderDet, this.productId, this.productName, this.productRate, this.orderWeight, this.orderQty});

  Result.fromJson(Map<String, dynamic> json) {
    orderDet = json['order_det'];
    productId = json['product_id'];
    productName = json['product_name'];
    productRate = json['product_rate'];
    orderWeight = json['order_weight'];
    orderQty = json['order_qty'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_det'] = orderDet;
    data['product_id'] = productId;
    data['product_name'] = productName;
    data['product_rate'] = productRate;
    data['order_weight'] = orderWeight;
    data['order_qty'] = orderQty;
    return data;
  }
}
