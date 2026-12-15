class CartItemsModel {
  bool? success;
  String? message;
  String? dateTime;
  List<Result>? result;

  CartItemsModel({this.success, this.message, this.dateTime, this.result});

  CartItemsModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    dateTime = json['date_time'];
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
    data['date_time'] = dateTime;
    if (result != null) {
      data['result'] = result!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Result {
  String? id;
  String? name;
  String? rate;
  String? qty;
  String? total;

  Result({this.id, this.name, this.rate, this.qty, this.total});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    rate = json['rate'];
    qty = json['qty'];
    total = json['total'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['rate'] = rate;
    data['qty'] = qty;
    data['total'] = total;
    return data;
  }
}
