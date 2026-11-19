import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/room_model.dart';
import '../../../routes/app_routes.dart';

class BillDetailController extends GetxController {
  late RoomModel room;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  
  final double electricityRate = 3500;
  final double waterRatePerPerson = 100000;
  final double internetRate = 100000;
  final double laundryRate = 50000;
  final double parkingRate = 100000;

  @override
  void onInit() {
    super.onInit();
    room = Get.arguments as RoomModel;
  }

  double get electricityTotal => (room.newElectricity - room.oldElectricity) * electricityRate;
  double get waterTotal => waterRatePerPerson * 1;
  double get parkingTotal => parkingRate * 1;
  double get totalBillAmount => room.price + electricityTotal + waterTotal + internetRate + laundryRate + parkingTotal;

  Future<void> saveAndSendInvoice() async {
    try {
      if (room.fcmToken != null && room.fcmToken!.isNotEmpty) {
        await _firestore.collection('notifications').add({
          'to': room.fcmToken,
          'title': '🔔 Thanh toán tiền phòng',
          'body': 'Phòng ${room.roomNumber}: Tổng phí tháng này là ${totalBillAmount.toInt()} đ. Vui lòng kiểm tra hóa đơn.',
          'createdAt': FieldValue.serverTimestamp(),
          'roomId': room.id,
        });
      }

      Get.snackbar(
        "Thành công",
        "Đã gửi thông báo đến điện thoại khách thuê ${room.tenantName}",
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar("Lỗi", "Không thể gửi thông báo: $e");
    }
  }

  void payInvoice() {
    final now = DateTime.now();
    Get.toNamed(Routes.PAYMENT_QR, arguments: {
      'roomNumber': room.roomNumber,
      'amount': totalBillAmount,
      'month': now.month,
      'year': now.year,
    });
  }
}
