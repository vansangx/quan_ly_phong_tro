import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/services/auth_service.dart';

class RepairRequestController extends GetxController {
  final _firestore = FirebaseFirestore.instance;
  final _storage = FirebaseStorage.instance;
  final _auth = Get.find<AuthService>();
  final _picker = ImagePicker();

  final descriptionController = TextEditingController();
  final selectedCategory = 'Điện'.obs;
  final imageFile = Rxn<File>();
  final isLoading = false.obs;

  final List<String> categories = [
    'Điện',
    'Nước',
    'Điều hòa',
    'Nội thất',
    'Vệ sinh',
    'Khác'
  ];

  // --- ADMIN FUNCTIONALITY ---
  bool get isAdmin => _auth.userRole.value == UserRole.admin;
  final adminRequests = <QueryDocumentSnapshot>[].obs;
  final selectedStatusFilter = 'all'.obs; // 'all', 'pending', 'in_progress', 'completed'

  @override
  void onInit() {
    super.onInit();
    if (isAdmin) {
      _listenToAdminRequests();
    }
  }

  void _listenToAdminRequests() {
    _firestore
        .collection('repair_requests')
        .where('adminId', isEqualTo: _auth.adminId.value)
        .snapshots()
        .listen((snapshot) {
      adminRequests.value = snapshot.docs;
    });
  }

  List<QueryDocumentSnapshot> get filteredAdminRequests {
    var list = adminRequests.toList();
    // Xắp xếp mới nhất lên đầu
    list.sort((a, b) {
      final aData = a.data() as Map<String, dynamic>;
      final bData = b.data() as Map<String, dynamic>;
      final aTime = aData['createdAt'] as Timestamp?;
      final bTime = bData['createdAt'] as Timestamp?;
      if (aTime == null && bTime == null) return 0;
      if (aTime == null) return 1;
      if (bTime == null) return -1;
      return bTime.compareTo(aTime);
    });

    if (selectedStatusFilter.value == 'all') {
      return list;
    }
    return list.where((doc) {
      final data = doc.data() as Map<String, dynamic>;
      return data['status'] == selectedStatusFilter.value;
    }).toList();
  }

  Future<void> updateRequestStatus(String requestId, String newStatus) async {
    try {
      await _firestore.collection('repair_requests').doc(requestId).update({
        'status': newStatus,
        'updatedAt': FieldValue.serverTimestamp(),
      });
      Get.snackbar("Thành công", "Đã cập nhật trạng thái yêu cầu",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.indigo, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Lỗi", "Không thể cập nhật: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  Future<void> deleteRequest(String requestId) async {
    try {
      await _firestore.collection('repair_requests').doc(requestId).delete();
      Get.snackbar("Thành công", "Đã xóa yêu cầu sửa chữa",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.indigo, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Lỗi", "Không thể xóa: $e",
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    }
  }

  // --- TENANT FUNCTIONALITY ---
  Future<void> pickImage() async {
    final XFile? picked = await _picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      imageFile.value = File(picked.path);
    }
  }

  Future<void> submitRequest() async {
    if (descriptionController.text.trim().isEmpty) {
      Get.snackbar("Lỗi", "Vui lòng mô tả tình trạng hư hỏng",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    final room = _auth.currentRoom.value;
    if (room == null) {
      Get.snackbar("Lỗi", "Không tìm thấy thông tin phòng",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;

    try {
      String? imageUrl;
      if (imageFile.value != null) {
        final ref = _storage
            .ref()
            .child('repair_requests/${room.id}/${DateTime.now().millisecondsSinceEpoch}.jpg');
        if (kIsWeb) {
          final bytes = await imageFile.value!.readAsBytes();
          await ref.putData(bytes);
        } else {
          await ref.putFile(imageFile.value!);
        }
        imageUrl = await ref.getDownloadURL();
      }

      await _firestore.collection('repair_requests').add({
        'roomId': room.id,
        'roomNumber': room.roomNumber,
        'adminId': room.adminId,
        'tenantName': room.tenantName,
        'category': selectedCategory.value,
        'description': descriptionController.text.trim(),
        'imageUrl': imageUrl,
        'status': 'pending', // pending, in_progress, completed
        'createdAt': FieldValue.serverTimestamp(),
      });

      Get.back();
      Get.snackbar("Thành công", "Yêu cầu sửa chữa của bạn đã được gửi đến chủ trọ",
          backgroundColor: Colors.green, colorText: Colors.white);
    } catch (e) {
      Get.snackbar("Lỗi", "Không thể gửi yêu cầu: $e",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    descriptionController.dispose();
    super.onClose();
  }
}
