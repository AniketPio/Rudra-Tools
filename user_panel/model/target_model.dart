class TargetsModel {
  bool? success;
  String? message;
  List<Result>? result;

  TargetsModel({this.success, this.message, this.result});

  TargetsModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? userId;
  String? userName;
  String? target;
  String? startDate;
  String? endDate;
  String? achieved;

  Result({this.userId, this.userName, this.target, this.startDate, this.endDate, this.achieved});

  Result.fromJson(Map<String, dynamic> json) {
    userId = json['user_id'];
    userName = json['user_name'];
    target = json['target'];
    startDate = json['start_date'];
    endDate = json['end_date'];
    achieved = json['achieved'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['user_id'] = userId;
    data['user_name'] = userName;
    data['target'] = target;
    data['start_date'] = startDate;
    data['end_date'] = endDate;
    data['achieved'] = achieved;
    return data;
  }
}
