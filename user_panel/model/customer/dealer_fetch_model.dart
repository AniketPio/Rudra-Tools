class DealerFetch {
  String? routeType;
  int? total;
  int? visited;
  int? unvisited;
  bool? success;
  String? message;
  List<Result>? result;

  DealerFetch(
      {this.routeType,
        this.total,
        this.visited,
        this.unvisited,
        this.success,
        this.message,
        this.result});

  DealerFetch.fromJson(Map<dynamic, dynamic> json) {
    routeType = json['route_type'];
    total = json['total'];
    visited = json['visited'];
    unvisited = json['unvisited'];
    success = json['success'];
    message = json['message'];
    if (json['result'] != null) {
      result = <Result>[];
      json['result'].forEach((v) {
        result!.add(new Result.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['route_type'] = this.routeType;
    data['total'] = this.total;
    data['visited'] = this.visited;
    data['unvisited'] = this.unvisited;
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.result != null) {
      data['result'] = this.result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Result {
  String? distId;
  String? distName;
  String? distShopName;
  String? distContact;
  bool? isVisited;

  Result(
      {this.distId,
        this.distName,
        this.distShopName,
        this.distContact,
        this.isVisited});

  Result.fromJson(Map<String, dynamic> json) {
    distId = json['dist_id'];
    distName = json['dist_name'];
    distShopName = json['dist_shop_name'];
    distContact = json['dist_contact'];
    isVisited = json['isVisited'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['dist_id'] = this.distId;
    data['dist_name'] = this.distName;
    data['dist_shop_name'] = this.distShopName;
    data['dist_contact'] = this.distContact;
    data['isVisited'] = this.isVisited;
    return data;
  }
}
