class ToursModel {
  bool? success;
  String? message;
  List<Result>? result;

  ToursModel({this.success, this.message, this.result});

  ToursModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? month;
  String? userName;
  String? tpId;
  List<MonthDetails>? monthDetails;

  Result({this.month, this.userName, this.tpId, this.monthDetails});

  Result.fromJson(Map<String, dynamic> json) {
    month = json['month'];
    userName = json['user_name'];
    tpId = json['tp_id'];
    if (json['month_details'] != null) {
      monthDetails = <MonthDetails>[];
      json['month_details'].forEach((v) {
        monthDetails!.add(MonthDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['month'] = month;
    data['user_name'] = userName;
    data['tp_id'] = tpId;
    if (monthDetails != null) {
      data['month_details'] = monthDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class MonthDetails {
  String? tpId;
  String? areaId;
  String? routeId;
  String? areaName;
  String? routeName;
  String? tourDate;
  String? targetCall;
  String? userId;
  String? userName;
  String? addedBy;
  String? addedByMe;
  bool? isEditable;

  MonthDetails({this.tpId, this.areaId, this.routeId, this.areaName, this.routeName, this.tourDate, this.targetCall, this.userId, this.userName, this.addedBy, this.isEditable, this.addedByMe});

  MonthDetails.fromJson(Map<String, dynamic> json) {
    tpId = json['tp_id'];
    areaId = json['area_id'];
    routeId = json['route_id'];
    areaName = json['area_name'];
    routeName = json['route_name'];
    tourDate = json['tour_date'];
    targetCall = json['target_call'];
    userId = json['user_id'];
    userName = json['user_name'];
    addedBy = json['added_by'];
    addedByMe = json['added_by_name'];
    isEditable = json['is_editable'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['tp_id'] = tpId;
    data['area_id'] = areaId;
    data['route_id'] = routeId;
    data['area_name'] = areaName;
    data['route_name'] = routeName;
    data['tour_date'] = tourDate;
    data['target_call'] = targetCall;
    data['user_id'] = userId;
    data['user_name'] = userName;
    data['added_by'] = addedBy;
    data['added_by_name'] = addedByMe;
    data['is_editable'] = isEditable;
    return data;
  }
}
