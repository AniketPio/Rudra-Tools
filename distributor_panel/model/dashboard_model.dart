class DashboardModel {
  bool? success;
  String? message;
  List<Result>? result;
  bool? isInReview;
  String? appVersionIos;
  String? appVersionAndroid;
  String? gpStoreLink;
  String? appleStoreLink;
  String? whatsNew;

  DashboardModel({this.success, this.message, this.result, this.isInReview, this.appVersionIos, this.appVersionAndroid, this.gpStoreLink, this.appleStoreLink, this.whatsNew});

  DashboardModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];

    isInReview = json['is_in_review'];
    appVersionIos = json['app_version_ios'];
    appVersionAndroid = json['app_version_android'];
    gpStoreLink = json['gp_store_link'];
    appleStoreLink = json['apple_store_link'];
    whatsNew = json['whats_new'];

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

    data['is_in_review'] = isInReview;
    data['app_version_ios'] = appVersionIos;
    data['app_version_android'] = appVersionAndroid;
    data['gp_store_link'] = gpStoreLink;
    data['apple_store_link'] = appleStoreLink;
    data['whats_new'] = whatsNew;

    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Result {
  List<Tours>? tours;
  List<Orders>? orders;

  Result({this.tours, this.orders});

  Result.fromJson(Map<String, dynamic> json) {
    if (json['tours'] != null) {
      tours = <Tours>[];
      json['tours'].forEach((v) {
        tours!.add(Tours.fromJson(v));
      });
    }
    if (json['orders'] != null) {
      orders = <Orders>[];
      json['orders'].forEach((v) {
        orders!.add(Orders.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (tours != null) {
      data['tours'] = tours!.map((v) => v.toJson()).toList();
    }
    if (orders != null) {
      data['orders'] = orders!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Tours {
  String? count;
  String? date;

  Tours({this.count, this.date});

  Tours.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    data['date'] = date;
    return data;
  }
}

class Orders {
  String? count;
  String? date;

  Orders({this.count, this.date});

  Orders.fromJson(Map<String, dynamic> json) {
    count = json['count'];
    date = json['date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['count'] = count;
    data['date'] = date;
    return data;
  }
}
