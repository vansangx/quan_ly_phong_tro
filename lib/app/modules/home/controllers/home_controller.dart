import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/models/room_model.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../data/services/auth_service.dart';

class HomeController extends GetxController {
  final RoomRepository _repository = RoomRepository();
  final _auth = Get.find<AuthService>();
  final rooms = <RoomModel>[].obs;

  final pendingRepairCount = 0.obs;

  @override
  void onInit() {
    super.onInit();
    // Lắng nghe dữ liệu của riêng chủ trọ này
    if (_auth.adminId.isNotEmpty) {
      rooms.bindStream(_repository.getRoomsStream(_auth.adminId.value));
      _listenToPendingRepairs();
    }
  }

  void _listenToPendingRepairs() {
    FirebaseFirestore.instance
        .collection('repair_requests')
        .where('adminId', isEqualTo: _auth.adminId.value)
        .where('status', isEqualTo: 'pending')
        .snapshots()
        .listen((snapshot) {
      pendingRepairCount.value = snapshot.docs.length;
    });
  }

  final selectedFilter = (-1).obs;

  int get totalRooms => rooms.where((r) => r.status != RoomStatus.maintenance).length;
  int get rentedCount => rooms.where((r) => r.status == RoomStatus.rented).length;
  int get availableCount => rooms.where((r) => r.status == RoomStatus.available).length;

  List<RoomModel> get filteredRooms {
    if (selectedFilter.value == 0) {
      return rooms.where((r) => r.status == RoomStatus.rented).toList();
    } else if (selectedFilter.value == 1) {
      return rooms.where((r) => r.status == RoomStatus.available).toList();
    }
    return rooms.where((r) => r.status != RoomStatus.maintenance).toList();
  }

  /// Tự động định dạng tên phòng để luôn bắt đầu bằng "P."
  String formatRoomNumber(String input) {
    String clean = input.trim();
    if (clean.isEmpty) return '';

    if (clean.toLowerCase().startsWith('phòng')) {
      clean = clean.substring(5).trim();
    } else if (clean.toLowerCase().startsWith('phong')) {
      clean = clean.substring(5).trim();
    }

    if (clean.toLowerCase().startsWith('p.')) {
      return 'P.${clean.substring(2).trim()}';
    } else if (clean.toLowerCase().startsWith('p') && clean.length > 1) {
      final rest = clean.substring(1).trim();
      if (rest.startsWith('.')) {
        return 'P.${rest.substring(1).trim()}';
      }
      return 'P.$rest';
    } else {
      return 'P.$clean';
    }
  }

  /// Gợi ý tên phòng tiếp theo chưa tồn tại (VD: P.101, P.102...)
  String get nextSuggestedRoomNumber {
    int maxNum = 100;
    for (final r in rooms) {
      final matches = RegExp(r'\d+').allMatches(r.roomNumber);
      for (final match in matches) {
        final num = int.tryParse(match.group(0)!);
        if (num != null && num > maxNum) {
          maxNum = num;
        }
      }
    }
    return 'P.${maxNum + 1}';
  }

  /// Kiểm tra xem tên phòng có bị trùng lặp không (không phân biệt hoa/thường)
  bool isRoomNumberDuplicate(String roomNumber, {String? excludeDocId}) {
    final formatted = formatRoomNumber(roomNumber).toLowerCase();
    return rooms.any((r) {
      if (excludeDocId != null && r.id == excludeDocId) return false;
      return r.roomNumber.trim().toLowerCase() == formatted;
    });
  }

  Future<bool> addRoom(String rawRoomNumber, double price) async {
    final formattedRoomNumber = formatRoomNumber(rawRoomNumber);
    if (formattedRoomNumber.isEmpty) {
      Get.snackbar(
        "Cảnh báo",
        "Vui lòng nhập tên/số phòng!",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
      );
      return false;
    }

    if (isRoomNumberDuplicate(formattedRoomNumber)) {
      Get.snackbar(
        "Cảnh báo",
        "Tên phòng '$formattedRoomNumber' đã tồn tại! Vui lòng nhập tên phòng khác.",
        backgroundColor: Colors.orange,
        colorText: Colors.white,
        duration: const Duration(seconds: 3),
      );
      return false;
    }

    try {
      if (_auth.adminId.value.isEmpty) {
        Get.snackbar(
          "Lỗi",
          "Không tìm thấy thông tin Admin. Vui lòng đăng nhập lại bằng tài khoản Admin!",
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
        return false;
      }

      final docId = FirebaseFirestore.instance.collection('rooms').doc().id;
      final newRoom = RoomModel(
        id: docId,
        adminId: _auth.adminId.value, // Gán chủ sở hữu
        roomNumber: formattedRoomNumber,
        price: price,
        status: RoomStatus.available,
      );
      await _repository.addRoom(newRoom);

      Get.snackbar(
        "Thành công",
        "Đã thêm phòng $formattedRoomNumber vào danh sách",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.indigo,
        colorText: Colors.white,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        "Lỗi",
        "Không thể thêm phòng: $e",
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return false;
    }
  }
}
