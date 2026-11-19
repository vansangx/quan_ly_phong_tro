enum RoomStatus { available, rented, maintenance }

enum DebtStatus { paid, partial, unpaid }

class RoomModel {
  final String id;
  final String? adminId; // ID của chủ trọ quản lý
  String roomNumber;
  double price;
  RoomStatus status;
  String? tenantName;
  String? tenantPhone;
  int oldElectricity;
  int newElectricity;
  int oldWater;
  int newWater;

  // Ảnh minh chứng đồng hồ điện / nước
  String? electricityMeterPhotoUrl;
  String? waterMeterPhotoUrl;

  // Thông tin hợp đồng & thanh toán
  DateTime? contractStartDate;
  DateTime? contractEndDate;
  double? depositAmount;
  String? contractTerms;
  String? tenantIdCard;
  String? fcmToken;
  String? idCardFrontUrl;
  String? idCardBackUrl;
  bool isPaid;
  double paidAmount; // Số tiền đã thanh toán (để hỗ trợ thanh toán thiếu)

  RoomModel({
    required this.id,
    this.adminId,
    required this.roomNumber,
    required this.price,
    required this.status,
    this.tenantName,
    this.tenantPhone,
    this.oldElectricity = 0,
    this.newElectricity = 0,
    this.oldWater = 0,
    this.newWater = 0,
    this.electricityMeterPhotoUrl,
    this.waterMeterPhotoUrl,
    this.contractStartDate,
    this.contractEndDate,
    this.depositAmount,
    this.contractTerms,
    this.tenantIdCard,
    this.fcmToken,
    this.idCardFrontUrl,
    this.idCardBackUrl,
    this.isPaid = false,
    this.paidAmount = 0.0,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'adminId': adminId,
      'roomNumber': roomNumber,
      'price': price,
      'status': status.name,
      'tenantName': tenantName,
      'tenantPhone': tenantPhone,
      'oldElectricity': oldElectricity,
      'newElectricity': newElectricity,
      'oldWater': oldWater,
      'newWater': newWater,
      'electricityMeterPhotoUrl': electricityMeterPhotoUrl,
      'waterMeterPhotoUrl': waterMeterPhotoUrl,
      'contractStartDate': contractStartDate?.toIso8601String(),
      'contractEndDate': contractEndDate?.toIso8601String(),
      'depositAmount': depositAmount,
      'contractTerms': contractTerms,
      'tenantIdCard': tenantIdCard,
      'fcmToken': fcmToken,
      'idCardFrontUrl': idCardFrontUrl,
      'idCardBackUrl': idCardBackUrl,
      'isPaid': isPaid,
      'paidAmount': paidAmount,
    };
  }

  factory RoomModel.fromMap(Map<String, dynamic> map, String docId) {
    double toDouble(dynamic value) {
      if (value == null) return 0.0;
      if (value is num) return value.toDouble();
      if (value is String) return double.tryParse(value) ?? 0.0;
      return 0.0;
    }

    int creationsToInt(dynamic value) {
      if (value == null) return 0;
      if (value is num) return value.toInt();
      if (value is String) return int.tryParse(value) ?? 0;
      return 0;
    }

    RoomStatus status;
    try {
      status = RoomStatus.values.byName(map['status'] ?? 'available');
    } catch (e) {
      status = RoomStatus.available;
    }

    final isPaidValue = map['isPaid'] ?? false;
    final parsedPaidAmount = toDouble(map['paidAmount']);

    return RoomModel(
      id: docId,
      adminId: map['adminId']?.toString(),
      roomNumber: map['roomNumber']?.toString() ?? '',
      price: toDouble(map['price']),
      status: status,
      tenantName: map['tenantName']?.toString(),
      tenantPhone: map['tenantPhone']?.toString(),
      oldElectricity: creationsToInt(map['oldElectricity']),
      newElectricity: creationsToInt(map['newElectricity']),
      oldWater: creationsToInt(map['oldWater']),
      newWater: creationsToInt(map['newWater']),
      electricityMeterPhotoUrl: map['electricityMeterPhotoUrl']?.toString(),
      waterMeterPhotoUrl: map['waterMeterPhotoUrl']?.toString(),
      contractStartDate: map['contractStartDate'] != null ? DateTime.tryParse(map['contractStartDate'].toString()) : null,
      contractEndDate: map['contractEndDate'] != null ? DateTime.tryParse(map['contractEndDate'].toString()) : null,
      depositAmount: toDouble(map['depositAmount']),
      contractTerms: map['contractTerms']?.toString(),
      tenantIdCard: map['tenantIdCard']?.toString(),
      fcmToken: map['fcmToken']?.toString(),
      idCardFrontUrl: map['idCardFrontUrl']?.toString(),
      idCardBackUrl: map['idCardBackUrl']?.toString(),
      isPaid: isPaidValue,
      paidAmount: parsedPaidAmount,
    );
  }

  double calculateTotal({double elecRate = 3500, double waterRate = 15000}) {
    int elecUsed = (newElectricity >= oldElectricity) ? (newElectricity - oldElectricity) : 0;
    int waterUsed = (newWater >= oldWater) ? (newWater - oldWater) : 0;
    return price + (elecUsed * elecRate) + (waterUsed * waterRate);
  }

  /// Số tiền thực tế đã đóng
  double get effectivePaidAmount {
    if (isPaid) {
      final total = calculateTotal();
      return paidAmount > total ? paidAmount : total;
    }
    return paidAmount;
  }

  /// Dư nợ còn lại của phòng
  double get remainingDebt {
    final total = calculateTotal();
    final paid = effectivePaidAmount;
    final diff = total - paid;
    return diff > 0 ? diff : 0.0;
  }

  /// Trạng thái công nợ
  DebtStatus get debtStatus {
    final total = calculateTotal();
    final paid = effectivePaidAmount;

    if (isPaid || (total > 0 && paid >= total)) {
      return DebtStatus.paid;
    } else if (paid > 0 && paid < total) {
      return DebtStatus.partial;
    } else {
      return DebtStatus.unpaid;
    }
  }
}
