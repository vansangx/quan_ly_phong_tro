import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/utils/formatters.dart';
import '../../../data/models/room_model.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class DashboardController extends GetxController {
  final RoomRepository _repository = RoomRepository();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final rooms = <RoomModel>[].obs;

  final selectedYear = DateTime.now().year.obs;
  final debtFilter = (-1).obs; // -1: Tất cả, 0: Chưa đóng, 1: Đóng thiếu, 2: Đã đóng

  @override
  void onInit() {
    super.onInit();
    final authService = Get.find<AuthService>();
    if (authService.adminId.value.isNotEmpty) {
      rooms.bindStream(_repository.getRoomsStream(authService.adminId.value));
    }
  }

  /// Danh sách các phòng đang được thuê
  List<RoomModel> get rentedRooms => rooms.where((r) => r.tenantName != null && r.status == RoomStatus.rented).toList();

  /// Đếm các hạng mục công nợ
  int get totalRentedCount => rentedRooms.length;
  int get unpaidCount => rentedRooms.where((r) => r.debtStatus == DebtStatus.unpaid).length;
  int get partialCount => rentedRooms.where((r) => r.debtStatus == DebtStatus.partial).length;
  int get paidCount => rentedRooms.where((r) => r.debtStatus == DebtStatus.paid).length;

  /// Tổng doanh thu dự kiến
  double get totalExpectedRevenue => rentedRooms.fold(0.0, (sum, r) => sum + r.calculateTotal());

  /// Tổng doanh thu thực tế đã thu
  double get totalCollectedRevenue => rentedRooms.fold(0.0, (sum, r) => sum + r.effectivePaidAmount);

  /// Tổng dư nợ chưa thu hồi được
  double get totalOutstandingDebt => rentedRooms.fold(0.0, (sum, r) => sum + r.remainingDebt);

  /// Tỷ lệ thu hồi nợ (%)
  double get collectionRatePercent {
    if (totalExpectedRevenue <= 0) return 0.0;
    final rate = (totalCollectedRevenue / totalExpectedRevenue) * 100;
    return rate > 100 ? 100.0 : rate;
  }

  /// Danh sách phòng theo bộ lọc công nợ
  List<RoomModel> get filteredDebtRooms {
    if (debtFilter.value == 0) {
      return rentedRooms.where((r) => r.debtStatus == DebtStatus.unpaid).toList();
    } else if (debtFilter.value == 1) {
      return rentedRooms.where((r) => r.debtStatus == DebtStatus.partial).toList();
    } else if (debtFilter.value == 2) {
      return rentedRooms.where((r) => r.debtStatus == DebtStatus.paid).toList();
    }
    return rentedRooms;
  }

  /// Cập nhật số tiền thanh toán của phòng
  Future<void> updateRoomPayment({
    required RoomModel room,
    required double paidAmount,
    required bool isFullyPaid,
  }) async {
    try {
      room.paidAmount = paidAmount;
      room.isPaid = isFullyPaid || (paidAmount >= room.calculateTotal() && room.calculateTotal() > 0);
      
      await _repository.updateRoomStatusAndContract(room);
      Get.snackbar(
        "Thành công",
        "Đã cập nhật thanh toán cho phòng ${room.roomNumber}",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade700,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar(
        "Lỗi",
        "Không thể cập nhật số tiền thanh toán: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Mở VietQR thanh toán phần tiền còn nợ
  void openVietQrPayment(RoomModel room) {
    final now = DateTime.now();
    final amountToPay = room.remainingDebt > 0 ? room.remainingDebt : room.calculateTotal();
    Get.toNamed(Routes.PAYMENT_QR, arguments: {
      'roomNumber': room.roomNumber,
      'amount': amountToPay,
      'month': now.month,
      'year': now.year,
    });
  }

  /// Gửi thông báo / tin nhắn nhắc nợ
  Future<void> sendDebtReminder(RoomModel room) async {
    final now = DateTime.now();
    final debt = room.remainingDebt > 0 ? room.remainingDebt : room.calculateTotal();
    final message = '''
🔔 THÔNG BÁO NHẮC NỢ TIỀN PHÒNG
Thân gửi anh/chị ${room.tenantName ?? ''} (Phòng ${room.roomNumber}),
Số tiền còn phải thanh toán cho tháng ${now.month}/${now.year} là: ${AppFormatters.formatCurrency(debt)}.
Vui lòng quét mã VietQR hoặc thanh toán sớm nhất có thể. Xin cảm ơn!
''';

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text("Nhắc nợ Phòng ${room.roomNumber}", style: const TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Nội dung nhắc nợ:", style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(message, style: const TextStyle(fontSize: 12)),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Đóng")),
          OutlinedButton.icon(
            onPressed: () {
              Get.back();
              Share.share(message.trim(), subject: 'Nhắc nợ tiền phòng ${room.roomNumber}');
            },
            icon: const Icon(Icons.share, size: 16),
            label: const Text("Chia sẻ / Zalo"),
          ),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            onPressed: () async {
              Get.back();
              if (room.fcmToken != null && room.fcmToken!.isNotEmpty) {
                await _firestore.collection('notifications').add({
                  'to': room.fcmToken,
                  'title': '🔔 Nhắc thanh toán tiền phòng',
                  'body': 'Phòng ${room.roomNumber}: Còn nợ ${AppFormatters.formatCurrency(debt)}. Vui lòng thanh toán.',
                  'createdAt': FieldValue.serverTimestamp(),
                  'roomId': room.id,
                });
                Get.snackbar("Thành công", "Đã gửi thông báo nhắc nợ đến điện thoại khách!", backgroundColor: Colors.green, colorText: Colors.white);
              } else {
                Get.snackbar("Thông báo", "Khách chưa đăng ký FCM token. Bạn có thể gửi tin nhắn qua Zalo/SMS.", backgroundColor: Colors.orange, colorText: Colors.white);
              }
            },
            icon: const Icon(Icons.notifications_active, size: 16),
            label: const Text("Gửi thông báo app"),
          ),
        ],
      ),
    );
  }
}
