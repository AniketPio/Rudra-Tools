class AttendanceModel {
  bool? success;
  String? message;
  List<Result>? result;

  AttendanceModel({this.success, this.message, this.result});

  AttendanceModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? userName;
  String? status;
  String? spend;
  String? startTime;
  String? startAddress;
  String? startLat;
  String? startLng;
  String? startImage;
  String? startMeter;
  String? endTime;
  String? endAddress;
  String? endLat;
  String? endLng;
  String? endImage;
  String? endMeter;
  String? date;
  String? isPaid;

  Result(
      {this.id,
        this.userName,
        this.status,
        this.spend,
        this.startTime,
        this.startAddress,
        this.startLat,
        this.startLng,
        this.startImage,
        this.startMeter,
        this.endTime,
        this.endAddress,
        this.endLat,
        this.endLng,
        this.endImage,
        this.endMeter,
        this.isPaid,
        this.date});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    userName = json['user_name'];
    status = json['status'];
    spend = json['spend'];
    startTime = json['start_time'];
    startAddress = json['start_address'];
    startLat = json['start_lat'];
    startLng = json['start_lng'];
    startImage = json['start_image'];
    startMeter = json['start_meter'];
    endTime = json['end_time'];
    endAddress = json['end_address'];
    endLat = json['end_lat'];
    endLng = json['end_lng'];
    endImage = json['end_image'];
    endMeter = json['end_meter'];
    date = json['date'];
    isPaid = json['is_paid'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['user_name'] = userName;
    data['status'] = status;
    data['spend'] = spend;
    data['start_time'] = startTime;
    data['start_address'] = startAddress;
    data['start_lat'] = startLat;
    data['start_lng'] = startLng;
    data['start_image'] = startImage;
    data['start_meter'] = startMeter;
    data['end_time'] = endTime;
    data['end_address'] = endAddress;
    data['end_lat'] = endLat;
    data['end_lng'] = endLng;
    data['end_image'] = endImage;
    data['end_meter'] = endMeter;
    data['date'] = date;
    data['is_paid'] = isPaid;
    return data;
  }
}