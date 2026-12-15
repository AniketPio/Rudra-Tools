class CustomerOrderModel {
  bool? success;
  String? message;
  List<Result>? result;

  CustomerOrderModel({this.success, this.message, this.result});

  CustomerOrderModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? ordId;
  String? ordName;
  String? ordDispatchDate;
  String? ordDate;
  String? ordTotal;
  bool? ordIsPlaced;
  String? ordUser;
  List<OrdDetails>? ordDetails;

  Result({this.ordId, this.ordName, this.ordDispatchDate, this.ordDate, this.ordTotal, this.ordIsPlaced, this.ordUser, this.ordDetails});

  Result.fromJson(Map<String, dynamic> json) {
    ordId = json['ord_id'];
    ordName = json['ord_name'];
    ordDispatchDate = json['ord_dispatch_date'];
    ordDate = json['ord_date'];
    ordTotal = json['ord_total'];
    ordIsPlaced = json['ord_is_placed'];
    ordUser = json['ord_user'];
    if (json['ord_details'] != null) {
      ordDetails = <OrdDetails>[];
      json['ord_details'].forEach((v) {
        ordDetails!.add(OrdDetails.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['ord_id'] = ordId;
    data['ord_name'] = ordName;
    data['ord_dispatch_date'] = ordDispatchDate;
    data['ord_date'] = ordDate;
    data['ord_total'] = ordTotal;
    data['ord_is_placed'] = ordIsPlaced;
    data['ord_user'] = ordUser;
    if (ordDetails != null) {
      data['ord_details'] = ordDetails!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class OrdDetails {
  String? name;
  String? code;
  String? qty;
  String? rate;
  String? total;

  OrdDetails({this.name, this.code, this.qty, this.rate, this.total});

  OrdDetails.fromJson(Map<String, dynamic> json) {
    name = json['name'];
    code = json['code'];
    qty = json['qty'];
    rate = json['rate'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['name'] = name;
    data['code'] = code;
    data['qty'] = qty;
    data['rate'] = rate;
    data['total'] = total;
    return data;
  }
}
