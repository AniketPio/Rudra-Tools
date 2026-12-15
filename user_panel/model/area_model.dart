class AreaModel {
  bool? success;
  String? message;
  List<Result>? result;

  AreaModel({this.success, this.message, this.result});

  AreaModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? value;
  String? routeId;

  Result({this.id, this.value, this.routeId});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    value = json['value'];
    routeId = json['routeId'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['value'] = value;
    data['routeId'] = routeId;
    return data;
  }
}
