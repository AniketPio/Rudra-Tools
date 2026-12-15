class CustomerModel {
  String? routeType;
  int? total;
  int? visited;
  int? unvisited;
  bool? success;
  String? message;
  List<Result>? result;

  CustomerModel({this.routeType, this.total, this.visited, this.unvisited, this.success, this.message, this.result});

  CustomerModel.fromJson(Map<dynamic, dynamic> json) {
    routeType = json['route_type'];
    total = json['total'];
    visited = json['visited'];
    unvisited = json['unvisited'];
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
    data['route_type'] = routeType;
    data['total'] = total;
    data['visited'] = visited;
    data['unvisited'] = unvisited;
    data['success'] = success;
    data['message'] = message;
    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Result {
  String? customerId;
  String? customerType;
  String? customerSubType;
  String? customerName;
  String? customerShopName;
  String? customerContact;
  String? customerAddress;
  String? customerCity;
  String? customerImage;
  bool? isDoctor;
  String? lat;
  String? lng;
  bool? isVisited;

  Result({this.customerId, this.customerType, this.customerSubType, this.customerName, this.customerShopName, this.customerContact, this.customerAddress, this.customerCity, this.customerImage, this.isDoctor, this.lat, this.lng, this.isVisited});

  Result.fromJson(Map<String, dynamic> json) {
    customerId = json['customer_id'];
    customerType = json['customer_type'];
    customerSubType = json['customer_sub_type'];
    customerName = json['customer_name'];
    customerShopName = json['customer_shop_name'];
    customerContact = json['customer_contact'];
    customerAddress = json['customer_address'];
    customerCity = json['customer_city'];
    customerImage = json['customer_image'];
    isDoctor = json['is_doctor'];
    lat = json['lat'];
    lng = json['lng'];
    isVisited = json['isVisited'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['customer_id'] = customerId;
    data['customer_type'] = customerType;
    data['customer_sub_type'] = customerSubType;
    data['customer_name'] = customerName;
    data['customer_shop_name'] = customerShopName;
    data['customer_contact'] = customerContact;
    data['customer_address'] = customerAddress;
    data['customer_city'] = customerCity;
    data['customer_image'] = customerImage;
    data['is_doctor'] = isDoctor;
    data['lat'] = lat;
    data['lng'] = lng;
    data['isVisited'] = isVisited;
    return data;
  }
}
