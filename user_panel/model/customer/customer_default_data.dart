class CustomerDefaultDataModel {
  bool? success;
  String? message;
  List<Result>? result;
  List<ResultTypes>? resultTypes;

  CustomerDefaultDataModel({this.success, this.message, this.result, this.resultTypes});

  CustomerDefaultDataModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['result'] != null) {
      result = <Result>[];
      json['result'].forEach((v) {
        result!.add(Result.fromJson(v));
      });
    }
    if (json['result_types'] != null) {
      resultTypes = <ResultTypes>[];
      json['result_types'].forEach((v) {
        resultTypes!.add(ResultTypes.fromJson(v));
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
    if (resultTypes != null) {
      data['result_types'] = resultTypes!.map((v) => v.toJson()).toList();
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
  String? address;
  String? latitude;
  String? longitude;
  String? gst;

  Result({this.id, this.typeId, this.typeName, this.subTypeId, this.subTypeName, this.shop, this.owner, this.contact, this.address, this.latitude, this.longitude, this.gst});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    typeId = json['type_id'];
    typeName = json['type_name'];
    subTypeId = json['sub_type_id'];
    subTypeName = json['sub_type_name'];
    shop = json['shop'];
    owner = json['owner'];
    contact = json['contact'];
    address = json['address'];
    latitude = json['latitude'];
    longitude = json['longitude'];
    gst = json['gst'];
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
    data['address'] = address;
    data['latitude'] = latitude;
    data['longitude'] = longitude;
    data['gst'] = gst;
    return data;
  }
}

class ResultTypes {
  String? id;
  String? value;

  ResultTypes({this.id, this.value});

  ResultTypes.fromJson(Map<String, dynamic> json) {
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
