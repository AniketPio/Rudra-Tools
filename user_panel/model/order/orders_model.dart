class OrdersModel {
  bool? success;
  String? message;
  List<Result>? result;

  OrdersModel({this.success, this.message, this.result});

  OrdersModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? id;
  String? custName;
  String? shopName;
  String? phoneNumber;
  String? orderTotal;
  String? orderId;
  String? lat;
  String? long;
  String? userName;
  String? orderDate;
  List<OrderItems>? orderItems;

  Result({this.id, this.custName, this.shopName, this.phoneNumber, this.orderTotal, this.orderId, this.lat, this.long, this.userName, this.orderDate, this.orderItems});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    custName = json['cust_name'];
    shopName = json['shop_name'];
    phoneNumber = json['phone_number'];
    orderTotal = json['order_total'];
    orderId = json['order_id'];
    lat = json['lat'];
    long = json['long'];
    userName = json['user_name'];
    orderDate = json['order_date'];
    if (json['order_items'] != null) {
      orderItems = <OrderItems>[];
      json['order_items'].forEach((v) {
        orderItems!.add(OrderItems.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['cust_name'] = custName;
    data['shop_name'] = shopName;
    data['phone_number'] = phoneNumber;
    data['order_total'] = orderTotal;
    data['order_id'] = orderId;
    data['lat'] = lat;
    data['long'] = long;
    data['user_name'] = userName;
    data['order_date'] = orderDate;
    if (orderItems != null) {
      data['order_items'] = orderItems!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrderItems {
  String? prodName;
  String? quantity;
  String? rate;
  String? total;

  OrderItems({this.prodName, this.quantity, this.rate, this.total});

  OrderItems.fromJson(Map<String, dynamic> json) {
    prodName = json['prod_name'];
    quantity = json['quantity'];
    rate = json['rate'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['prod_name'] = prodName;
    data['quantity'] = quantity;
    data['rate'] = rate;
    data['total'] = total;
    return data;
  }
}
