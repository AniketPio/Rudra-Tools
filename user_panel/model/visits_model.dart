class VisitsModel {
  bool? success;
  String? message;
  List<Result>? result;

  VisitsModel({this.success, this.message, this.result});

  VisitsModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? visitId;
  String? userName;
  String? comment;
  String? shopName;
  String? visitDate;
  String? nextDate;
  String? lat;
  String? lng;
  String? address;
  bool? isOrder;

  Result({this.visitId, this.userName, this.comment, this.shopName, this.visitDate, this.nextDate, this.lat, this.lng, this.address, this.isOrder});

  Result.fromJson(Map<String, dynamic> json) {
    visitId = json['visit_id'];
    userName = json['user_name'];
    comment = json['comment'];
    shopName = json['shop_name'];
    visitDate = json['visit_date'];
    nextDate = json['next_date'];
    lat = json['lat'];
    lng = json['lng'];
    address = json['address'];
    isOrder = json['isOrder'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['visit_id'] = visitId;
    data['user_name'] = userName;
    data['comment'] = comment;
    data['shop_name'] = shopName;
    data['visit_date'] = visitDate;
    data['next_date'] = nextDate;
    data['lat'] = lat;
    data['lng'] = lng;
    data['address'] = address;
    data['isOrder'] = isOrder;
    return data;
  }
}
