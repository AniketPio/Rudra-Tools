class CustomerModificationModel {
  bool? success;
  String? message;
  String? route;
  String? area;
  String? shop;

  CustomerModificationModel({this.success, this.message, this.route, this.area, this.shop});

  CustomerModificationModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    route = json['route'];
    area = json['area'];
    shop = json['shop'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    data['route'] = route;
    data['area'] = area;
    data['shop'] = shop;
    return data;
  }
}
