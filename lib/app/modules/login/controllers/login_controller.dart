import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class LoginController extends GetxController {
  final roomNameController = TextEditingController();
  final phoneController = TextEditingController();

  final roomRepository = RoomRepository();
  final authService = Get.find<AuthService>();

  final isLoading = false.obs;

  void login() async {
    final accountInput = roomNameController.text.trim();
    final passwordInput = phoneController.text.trim();

    if (accountInput.isEmpty || passwordInput.isEmpty) {
      Get.snackbar("Lỗi", "Vui lòng nhập đầy đủ thông tin",
          backgroundColor: Colors.orangeAccent, colorText: Colors.white);
      return;
    }

    isLoading.value = true;

    try {
      // 1. Login Hardcoded Admin (admin/admin123 hoặc 999/999)
      if ((accountInput == "admin" && passwordInput == "admin123") ||
          (accountInput == "999" && passwordInput == "999")) {
        String adminId = (accountInput == "999") ? "admin_999" : "admin_main";
        authService.loginAsAdmin(adminId);
        Get.offAllNamed(Paths.HOME);
        return;
      }

      // 2. Login Landlord qua Username hoặc Email
      final cleanInput = accountInput.toLowerCase();
      String authEmail = cleanInput.contains('@') ? cleanInput : '$cleanInput@quanlyphongtro.com';

      try {
        final userCredential = await FirebaseAuth.instance.signInWithEmailAndPassword(
          email: authEmail,
          password: passwordInput,
        );
        final uid = userCredential.user!.uid;
        authService.loginAsAdmin(uid);
        Get.offAllNamed(Paths.HOME);
        return;
      } catch (_) {
        // Fallback: Tìm trong Firestore collection 'admins' theo username hoặc email
        var adminDocs = await FirebaseFirestore.instance
            .collection('admins')
            .where('username', isEqualTo: cleanInput)
            .get();

        if (adminDocs.docs.isEmpty) {
          adminDocs = await FirebaseFirestore.instance
              .collection('admins')
              .where('email', isEqualTo: cleanInput)
              .get();
        }

        if (adminDocs.docs.isNotEmpty) {
          final doc = adminDocs.docs.first;
          final data = doc.data();
          if (data['password'] == null || data['password'] == passwordInput) {
            authService.loginAsAdmin(doc.id);
            Get.offAllNamed(Paths.HOME);
            return;
          }
        }
      }

      // 3. Login Tenant qua Số phòng & Số điện thoại
      final room = await roomRepository.loginWithRoom(accountInput, passwordInput);

      if (room != null) {
        authService.loginAsTenant(room);
        Get.offAllNamed(Paths.TENANT_HOME);
      } else {
        Get.snackbar("Lỗi đăng nhập", "Tên đăng nhập/Số phòng hoặc Mật khẩu/SĐT không chính xác",
            backgroundColor: Colors.redAccent, colorText: Colors.white);
      }
    } catch (e) {
      Get.snackbar("Lỗi", "Đã xảy ra lỗi: $e",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    roomNameController.dispose();
    phoneController.dispose();
    super.onClose();
  }
}
