class BrochureModel {
  bool? success;
  String? message;
  List<Brochure>? brochures;

  BrochureModel({this.success, this.message, this.brochures});

  BrochureModel.fromJson(Map<dynamic, dynamic> json) {
    success = json['success'];
    message = json['message'];
    if (json['brochures'] != null) {
      brochures = <Brochure>[];
      json['brochures'].forEach((v) {
        brochures!.add(Brochure.fromJson(v));
      });
    }
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['message'] = message;
    if (brochures != null) {
      data['brochures'] = brochures!.map((v) => v.toJson()).toList();
    }
    return data;
  }
}

class Brochure {
  String? note;
  String? file;

  Brochure({this.note, this.file});

  Brochure.fromJson(Map<String, dynamic> json) {
    note = json['note'];
    file = json['file'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['note'] = note;
    data['file'] = file;
    return data;
  }
}