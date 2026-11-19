class TenantModel {
  String? id;
  String? name;
  String? phone;
  String? idCard;

  TenantModel({this.id, this.name, this.phone, this.idCard});

  TenantModel.fromJson(Map<String, dynamic> json) {
    id = json['id'];
    name = json['name'];
    phone = json['phone'];
    idCard = json['id_card'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['id'] = id;
    data['name'] = name;
    data['phone'] = phone;
    data['id_card'] = idCard;
    return data;
  }
}
