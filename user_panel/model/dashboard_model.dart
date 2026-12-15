class DashboardModel {
  String? attendanceStatus;
  String? dayInTime;
  String? dayOutTime;
  String? spendTime;
  bool? isActive;
  String? currentUsername;
  String? currentPassword;
  String? currentApi;
  bool? isInReview;
  String? appVersionIos;
  String? appVersionAndroid;
  String? gpStoreLink;
  String? appleStoreLink;
  String? whatsNew;
  List<ResultMonthCount>? resultMonthCount;
  List<ResultVisitOverview>? resultVisitOverview;
  List<ResultArea>? resultArea;
  List<ResultRoute>? resultRoute;

  DashboardModel({
    this.attendanceStatus,
    this.dayInTime,
    this.dayOutTime,
    this.spendTime,
    this.isActive,
    this.currentUsername,
    this.currentPassword,
    this.currentApi,
    this.isInReview,
    this.appVersionIos,
    this.appVersionAndroid,
    this.gpStoreLink,
    this.appleStoreLink,
    this.whatsNew,
    this.resultMonthCount,
    this.resultVisitOverview,
    this.resultArea,
    this.resultRoute,
  });

  DashboardModel.fromJson(Map<dynamic, dynamic> json) {
    attendanceStatus = json['attendance_status'];
    dayInTime = json['day_in_time'];
    dayOutTime = json['day_out_time'];
    spendTime = json['spend_time'];
    isActive = json['is_active'];
    currentUsername = json['current_username'];
    currentPassword = json['current_password'];
    currentApi = json['current_api'];

    isInReview = json['is_in_review'];
    appVersionIos = json['app_version_ios'];
    appVersionAndroid = json['app_version_android'];
    gpStoreLink = json['gp_store_link'];
    appleStoreLink = json['apple_store_link'];
    whatsNew = json['whats_new'];

    if (json['result_month_count'] != null) {
      resultMonthCount = <ResultMonthCount>[];
      json['result_month_count'].forEach((v) {
        resultMonthCount!.add(ResultMonthCount.fromJson(v));
      });
    }
    if (json['result_visit_overview'] != null) {
      resultVisitOverview = <ResultVisitOverview>[];
      json['result_visit_overview'].forEach((v) {
        resultVisitOverview!.add(ResultVisitOverview.fromJson(v));
      });
    }
    if (json['result_area'] != null) {
      resultArea = <ResultArea>[];
      json['result_area'].forEach((v) {
        resultArea!.add(ResultArea.fromJson(v));
      });
    }
    if (json['result_route'] != null) {
      resultRoute = <ResultRoute>[];
      json['result_route'].forEach((v) {
        resultRoute!.add(ResultRoute.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['attendance_status'] = attendanceStatus;
    data['day_in_time'] = dayInTime;
    data['day_out_time'] = dayOutTime;
    data['spend_time'] = spendTime;
    data['is_active'] = isActive;
    data['current_username'] = currentUsername;
    data['current_password'] = currentPassword;
    data['current_api'] = currentApi;

    data['is_in_review'] = isInReview;
    data['app_version_ios'] = appVersionIos;
    data['app_version_android'] = appVersionAndroid;
    data['gp_store_link'] = gpStoreLink;
    data['apple_store_link'] = appleStoreLink;
    data['whats_new'] = whatsNew;

    if (resultMonthCount != null) {
      data['result_month_count'] = resultMonthCount!.map((v) => v.toJson()).toList();
    }
    if (resultVisitOverview != null) {
      data['result_visit_overview'] = resultVisitOverview!.map((v) => v.toJson()).toList();
    }
    if (resultArea != null) {
      data['result_area'] = resultArea!.map((v) => v.toJson()).toList();
    }
    if (resultRoute != null) {
      data['result_route'] = resultRoute!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ResultMonthCount {
  String? monthTourCount;
  String? monthVisitCount;
  String? monthCustomerCount;
  String? monthAttendanceCount;
  String? monthLeavesCount;

  ResultMonthCount({this.monthTourCount, this.monthVisitCount, this.monthCustomerCount, this.monthAttendanceCount, this.monthLeavesCount});

  ResultMonthCount.fromJson(Map<String, dynamic> json) {
    monthTourCount = json['month_tour_count'];
    monthVisitCount = json['month_visit_count'];
    monthCustomerCount = json['month_customer_count'];
    monthAttendanceCount = json['month_attendance_count'];
    monthLeavesCount = json['month_leaves_count'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['month_tour_count'] = monthTourCount;
    data['month_visit_count'] = monthVisitCount;
    data['month_customer_count'] = monthCustomerCount;
    data['month_attendance_count'] = monthAttendanceCount;
    data['month_leaves_count'] = monthLeavesCount;
    return data;
  }
}

class ResultVisitOverview {
  List<ResultCounts>? tours;
  List<ResultCounts>? visits;

  ResultVisitOverview({this.tours, this.visits});

  ResultVisitOverview.fromJson(Map<String, dynamic> json) {
    if (json['tours'] != null) {
      tours = <ResultCounts>[];
      json['tours'].forEach((v) {
        tours!.add(ResultCounts.fromJson(v));
      });
    }
    if (json['visits'] != null) {
      visits = <ResultCounts>[];
      json['visits'].forEach((v) {
        visits!.add(ResultCounts.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    if (tours != null) {
      data['tours'] = tours!.map((v) => v.toJson()).toList();
    }
    if (visits != null) {
      data['visits'] = visits!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class ResultCounts {
  String? count;
  String? date;

  ResultCounts({this.count, this.date});

  ResultCounts.fromJson(Map<String, dynamic> json) {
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

class ResultArea {
  String? id;
  String? value;

  ResultArea({this.id, this.value});

  ResultArea.fromJson(Map<String, dynamic> json) {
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

class ResultRoute {
  String? id;
  String? value;
  String? areaId;

  ResultRoute({this.id, this.value, this.areaId});

  ResultRoute.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    value = json['value'];
    areaId = json['area_id'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['value'] = value;
    data['area_id'] = areaId;
    return data;
  }
}
