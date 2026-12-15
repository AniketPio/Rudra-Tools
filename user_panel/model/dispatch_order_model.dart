class DispatchOrderModel {
  bool? success;
  String? message;
  List<Result>? result;

  DispatchOrderModel({this.success, this.message, this.result});

  DispatchOrderModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? orderId;
  String? orderDate;
  String? dispatchDate;
  String? distShopName;
  String? shopName;
  String? orderQuantity;

  Result({this.orderId, this.orderDate, this.dispatchDate, this.distShopName, this.shopName, this.orderQuantity});

  Result.fromJson(Map<String, dynamic> json) {
    orderId = json['order_id'];
    orderDate = json['order_date'];
    dispatchDate = json['dispatch_date'];
    distShopName = json['dist_shop_name'];
    shopName = json['shop_name'];
    orderQuantity = json['order_quantity'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['order_id'] = orderId;
    data['order_date'] = orderDate;
    data['dispatch_date'] = dispatchDate;
    data['dist_shop_name'] = distShopName;
    data['shop_name'] = shopName;
    data['order_quantity'] = orderQuantity;
    return data;
  }
}
