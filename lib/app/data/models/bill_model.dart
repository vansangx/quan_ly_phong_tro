class BillModel {
  String? id;
  String? roomId;
  DateTime? date;
  double? electricityIndex;
  double? waterIndex;
  double? totalAmount;
  bool? isPaid;

  BillModel({
    this.id,
    this.roomId,
    this.date,
    this.electricityIndex,
    this.waterIndex,
    this.totalAmount,
    this.isPaid,
  });

  BillModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    roomId = json['room_id'];
    date = json['date'] != null ? DateTime.parse(json['date']) : null;
    electricityIndex = json['electricity_index']?.toDouble();
    waterIndex = json['water_index']?.toDouble();
    totalAmount = json['total_amount']?.toDouble();
    isPaid = json['is_paid'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['room_id'] = roomId;
    data['date'] = date?.toIso8601String();
    data['electricity_index'] = electricityIndex;
    data['water_index'] = waterIndex;
    data['total_amount'] = totalAmount;
    data['is_paid'] = isPaid;
    return data;
  }
}
