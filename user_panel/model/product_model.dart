class ProductModel {
  bool? success;
  String? message;
  List<Result>? result;
  List<Scheme>? scheme;
  List<ProdDiscount>? prodDiscount;

  ProductModel(
      {this.success,
        this.message,
        this.result,
        this.scheme,
        this.prodDiscount});

  ProductModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['result'] != null) {
      result = <Result>[];
      json['result'].forEach((v) {
        result!.add(new Result.fromJson(v));
      });
    }
    if (json['scheme'] != null) {
      scheme = <Scheme>[];
      json['scheme'].forEach((v) {
        scheme!.add(new Scheme.fromJson(v));
      });
    }
    if (json['prod_discount'] != null) {
      prodDiscount = <ProdDiscount>[];
      json['prod_discount'].forEach((v) {
        prodDiscount!.add(new ProdDiscount.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['success'] = this.success;
    data['message'] = this.message;
    if (this.result != null) {
      data['result'] = this.result!.map((v) => v.toJson()).toList();
    }
    if (this.scheme != null) {
      data['scheme'] = this.scheme!.map((v) => v.toJson()).toList();
    }
    if (this.prodDiscount != null) {
      data['prod_discount'] =
          this.prodDiscount!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Result {
  String? productId;
  String? productName;
  String? productCode;
  String? rateOne;
  String? rateTwo;
  String? rateThree;

  Result(
      {this.productId,
        this.productName,
        this.productCode,
        this.rateOne,
        this.rateTwo,
        this.rateThree});

  Result.fromJson(Map<String, dynamic> json) {
    productId = json['product_id'];
    productName = json['product_name'];
    productCode = json['product_code'];
    rateOne = json['rate_one'];
    rateTwo = json['rate_two'];
    rateThree = json['rate_three'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['product_id'] = this.productId;
    data['product_name'] = this.productName;
    data['product_code'] = this.productCode;
    data['rate_one'] = this.rateOne;
    data['rate_two'] = this.rateTwo;
    data['rate_three'] = this.rateThree;
    return data;
  }
}

class Scheme {
  String? schemeId;
  String? schemeName;
  String? schemeDiscount;

  String? get value => schemeDiscount;
  String? get id => schemeId;

  Scheme({this.schemeId, this.schemeName, this.schemeDiscount});

  Scheme.fromJson(Map<String, dynamic> json) {
    schemeId = json['scheme_id'];
    schemeName = json['scheme_name'];
    schemeDiscount = json['scheme_discount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['scheme_id'] = this.schemeId;
    data['scheme_name'] = this.schemeName;
    data['scheme_discount'] = this.schemeDiscount;
    return data;
  }
}

class ProdDiscount {
  String? discountId;
  String? discountProdId;
  String? discountProdDiscount;

  String? get value => discountProdDiscount;
  String? get id => discountId;

  ProdDiscount(
      {this.discountId, this.discountProdId, this.discountProdDiscount});

  ProdDiscount.fromJson(Map<String, dynamic> json) {
    discountId = json['discount_id'];
    discountProdId = json['discount_prod_id'];
    discountProdDiscount = json['discount_prod_discount'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = new Map<String, dynamic>();
    data['discount_id'] = this.discountId;
    data['discount_prod_id'] = this.discountProdId;
    data['discount_prod_discount'] = this.discountProdDiscount;
    return data;
  }
}
