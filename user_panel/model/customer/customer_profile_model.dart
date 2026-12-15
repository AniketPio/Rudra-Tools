class CustomerProfileModel {
  bool? success;
  String? message;
  List<Result>? result;

  CustomerProfileModel({this.success, this.message, this.result});

  CustomerProfileModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? typeId;
  String? typeName;
  String? subTypeId;
  String? subTypeName;
  String? shop;
  String? owner;
  String? contact;
  String? city;
  String? pinCode;
  String? address;
  String? image;
  String? latitude;
  String? longitude;
  String? gst;
  String? areaId;
  String? areaName;
  String? routeId;
  String? routeName;
  String? addedById;
  String? addedByName;
  String? addedDate;
  String? totalVisits;
  List<VisitData>? visitData;
  String? totalOrders;
  List<OrderData>? orderData;

  Result(
      {this.id,
      this.typeId,
      this.typeName,
      this.subTypeId,
      this.subTypeName,
      this.shop,
      this.owner,
      this.contact,
      this.city,
      this.pinCode,
      this.address,
      this.image,
      this.latitude,
      this.longitude,
      this.gst,
      this.areaId,
      this.areaName,
      this.routeId,
      this.routeName,
      this.addedById,
      this.addedByName,
      this.addedDate,
      this.totalVisits,
      this.visitData,
      this.totalOrders,
      this.orderData});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    typeId = json['type_id'];
    typeName = json['type_name'];
    subTypeId = json['sub_type_id'];
    subTypeName = json['sub_type_name'];
    shop = json['shop'];
    owner = json['owner'];
    contact = json['contact'];
    city = json['city'];
    pinCode = json['pin_code'];
    address = json['address'];
    image = json['image'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    gst = json['gst'];
    areaId = json['area_id'];
    areaName = json['area_name'];
    routeId = json['route_id'];
    routeName = json['route_name'];
    addedById = json['added_by_id'];
    addedByName = json['added_by_name'];
    addedDate = json['added_date'];
    totalVisits = json['total_visits'];
    if (json['visit_data'] != null) {
      visitData = <VisitData>[];
      json['visit_data'].forEach((v) {
        visitData!.add(VisitData.fromJson(v));
      });
    }
    totalOrders = json['total_orders'];
    if (json['order_data'] != null) {
      orderData = <OrderData>[];
      json['order_data'].forEach((v) {
        orderData!.add(OrderData.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['type_id'] = typeId;
    data['type_name'] = typeName;
    data['sub_type_id'] = subTypeId;
    data['sub_type_name'] = subTypeName;
    data['shop'] = shop;
    data['owner'] = owner;
    data['contact'] = contact;
    data['city'] = city;
    data['pin_code'] = pinCode;
    data['address'] = address;
    data['image'] = image;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['gst'] = gst;
    data['area_id'] = areaId;
    data['area_name'] = areaName;
    data['route_id'] = routeId;
    data['route_name'] = routeName;
    data['added_by_id'] = addedById;
    data['added_by_name'] = addedByName;
    data['added_date'] = addedDate;
    data['total_visits'] = totalVisits;
    if (visitData != null) {
      data['visit_data'] = visitData!.map((v) => v.toJson()).toList();
    }
    data['total_orders'] = totalOrders;
    if (orderData != null) {
      data['order_data'] = orderData!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class VisitData {
  String? addedById;
  String? addedByName;
  String? date;
  String? note;

  VisitData({this.addedById, this.addedByName, this.date, this.note});

  VisitData.fromJson(Map<String, dynamic> json) {
    addedById = json['added_by_id'];
    addedByName = json['added_by_name'];
    date = json['date'];
    note = json['note'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['added_by_id'] = addedById;
    data['added_by_name'] = addedByName;
    data['date'] = date;
    data['note'] = note;
    return data;
  }
}

class OrderData {
  String? id;
  String? date;
  String? total;
  List<Details>? details;
  String? addedById;
  String? addedByName;

  OrderData({this.id, this.date, this.total, this.details, this.addedById, this.addedByName});

  OrderData.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    date = json['date'];
    total = json['total'];
    if (json['details'] != null) {
      details = <Details>[];
      json['details'].forEach((v) {
        details!.add(Details.fromJson(v));
      });
    }
    addedById = json['added_by_id'];
    addedByName = json['added_by_name'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['date'] = date;
    data['total'] = total;
    if (details != null) {
      data['details'] = details!.map((v) => v.toJson()).toList();
    }
    data['added_by_id'] = addedById;
    data['added_by_name'] = addedByName;
    return data;
  }
}

class Details {
  String? productName;
  String? quantity;
  String? rate;
  String? total;

  Details({this.productName, this.quantity, this.rate, this.total});

  Details.fromJson(Map<String, dynamic> json) {
    productName = json['product_name'];
    quantity = json['quantity'];
    rate = json['rate'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['product_name'] = productName;
    data['quantity'] = quantity;
    data['rate'] = rate;
    data['total'] = total;
    return data;
  }
}
