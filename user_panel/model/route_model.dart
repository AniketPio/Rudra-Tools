class RouteModel {
  bool? success;
  String? message;
  List<Routes>? routes;

  RouteModel({this.success, this.message, this.routes});

  RouteModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['routes'] != null) {
      routes = <Routes>[];
      json['routes'].forEach((v) {
        routes!.add(Routes.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (routes != null) {
      data['routes'] = routes!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Routes {
  String? id;
  String? name;
  String? areaId;

  Routes({this.id, this.name, this.areaId});

  Routes.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    areaId = json['area_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['area_id'] = areaId;
    return data;
  }
}
