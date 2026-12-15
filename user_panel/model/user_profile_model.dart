class UserProfileModel {
  bool? success;
  String? message;
  List<Result>? result;

  UserProfileModel({this.success, this.message, this.result});

  UserProfileModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? name;
  String? type;
  String? taAllowance;
  List<SubDetails>? areas;
  List<SubDetails>? team;

  Result({this.name, this.type, this.taAllowance, this.areas, this.team});

  Result.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    type = json['type'];
    taAllowance = json['ta_allowance'];
    if (json['areas'] != null) {
      areas = <SubDetails>[];
      json['areas'].forEach((v) {
        areas!.add(SubDetails.fromJson(v));
      });
    }
    if (json['team'] != null) {
      team = <SubDetails>[];
      json['team'].forEach((v) {
        team!.add(SubDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['type'] = type;
    data['ta_allowance'] = taAllowance;
    if (areas != null) {
      data['areas'] = areas!.map((v) => v.toJson()).toList();
    }
    if (team != null) {
      data['team'] = team!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class SubDetails {
  String? id;
  String? value;

  SubDetails({this.id, this.value});

  SubDetails.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    value = json['value'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['value'] = value;
    return data;
  }
}
