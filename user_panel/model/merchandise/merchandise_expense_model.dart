class MerchandiseExpenseModel {
  bool? success;
  String? message;
  List<Result>? result;

  MerchandiseExpenseModel({this.success, this.message, this.result});

  MerchandiseExpenseModel.fromJson(Map<dynamic, dynamic> json) {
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
  String? shopName;
  String? marchName;
  String? quantity;
  String? price;
  String? image;
  String? addedDate;

  Result({this.id, this.shopName, this.marchName, this.quantity, this.price, this.image, this.addedDate});

  Result.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    shopName = json['shop_name'];
    marchName = json['march_name'];
    quantity = json['quantity'];
    price = json['price'];
    image = json['image'];
    addedDate = json['added_date'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['shop_name'] = shopName;
    data['march_name'] = marchName;
    data['quantity'] = quantity;
    data['price'] = price;
    data['image'] = image;
    data['added_date'] = addedDate;
    return data;
  }
}
