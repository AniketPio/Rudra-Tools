class LeaveModel {
  bool? success;
  String? message;
  List<Result>? result;

  LeaveModel({this.success, this.message, this.result});

  LeaveModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? title;
  String? start;
  String? end;
  String? noOfDays;
  String? status;

  Result({this.id, this.title, this.start, this.end, this.noOfDays, this.status});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    title = json['title'];
    start = json['start'];
    end = json['end'];
    noOfDays = json['no_of_days'];
    status = json['status'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['title'] = title;
    data['start'] = start;
    data['end'] = end;
    data['no_of_days'] = noOfDays;
    data['status'] = status;
    return data;
  }
}
