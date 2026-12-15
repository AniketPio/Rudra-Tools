class ExpenseViewModel {
  bool? success;
  String? message;
  List<ExpenseResult>? result;

  ExpenseViewModel({this.success, this.message, this.result});

  ExpenseViewModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['result'] != null) {
      result = <ExpenseResult>[];
      json['result'].forEach((v) {
        result!.add(ExpenseResult.fromJson(v));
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

/// One expense entry (Kotlin: ExpenseResult).
class ExpenseResult {
  String? updateId;
  String? allowName;
  String? allowDate;
  String? allowAmt;
  String? note;
  String? approval; // "0" rejected, "1" approved, "2" pending by RSM
  String? imgExpense;

  ExpenseResult({this.updateId, this.allowName, this.allowDate, this.allowAmt, this.approval,this.note, this.imgExpense});

  ExpenseResult.fromJson(Map<String, dynamic> json) {
    updateId = (json['spe_id'] ?? json['spe_id'])?.toString();
    allowName = json['allow_name']?.toString();
    allowDate = json['allow_date']?.toString();
    allowAmt = json['allow_amt']?.toString();
    note = json['note']?.toString();
    approval = json['approval']?.toString();
    imgExpense = json['allow_img']?.toString();
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['spe_id'] = updateId;
    data['allow_name'] = allowName;
    data['allow_date'] = allowDate;
    data['allow_amt'] = allowAmt;
    data['note'] = note;
    data['approval'] = approval;
    data['allow_img'] = imgExpense;
    return data;
  }
}