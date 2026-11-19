import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../data/services/auth_service.dart';
import '../../../routes/app_routes.dart';

class RegisterController extends GetxController {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _authService = Get.find<AuthService>();

  final usernameController = TextEditingController(); // Hỗ trợ Username hoặc Email
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  final fullNameController = TextEditingController();
  final phoneController = TextEditingController();
  final houseNameController = TextEditingController();
  final addressController = TextEditingController();

  final selectedBankId = 'MB'.obs;
  final accountNoController = TextEditingController();
  final accountNameController = TextEditingController();

  final isLoading = false.obs;

  final Map<String, String> popularBanks = {
    'MB': 'MBBank - Ngân hàng Quân Đội',
    'VCB': 'Vietcombank - Ngân hàng Ngoại Thương',
    'TCB': 'Techcombank - Kỹ Thương',
    'ACB': 'ACB - Ngân hàng Á Châu',
    'VPB': 'VPBank - Việt Nam Thịnh Vượng',
    'ICB': 'VietinBank - Công Thương',
    'BIDV': 'BIDV - Đầu tư và Phát triển',
    'TPB': 'TPBank - Tiên Phong',
    'STB': 'Sacombank - Sài Gòn Thương Tín',
  };

  Future<void> register() async {
    final accountInput = usernameController.text.trim();
    final password = passwordController.text.trim();
    final confirmPassword = confirmPasswordController.text.trim();
    final fullName = fullNameController.text.trim();
    final phone = phoneController.text.trim();
    final houseName = houseNameController.text.trim();
    final address = addressController.text.trim();
    final accountNo = accountNoController.text.trim();
    final accountName = accountNameController.text.trim().toUpperCase();

    // Validation
    if (accountInput.isEmpty || accountInput.length < 3) {
      Get.snackbar("Cảnh báo", "Tên đăng nhập / Email phải có ít nhất 3 ký tự",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (password.length < 6) {
      Get.snackbar("Cảnh báo", "Mật khẩu phải có ít nhất 6 ký tự",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (password != confirmPassword) {
      Get.snackbar("Cảnh báo", "Mật khẩu xác nhận không khớp",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (fullName.isEmpty || phone.isEmpty || houseName.isEmpty || address.isEmpty) {
      Get.snackbar("Cảnh báo", "Vui lòng điền đầy đủ thông tin nhà trọ và địa chỉ",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    if (accountNo.isEmpty || accountName.isEmpty) {
      Get.snackbar("Cảnh báo", "Vui lòng nhập đầy đủ thông tin tài khoản ngân hàng nhận tiền",
          backgroundColor: Colors.orange, colorText: Colors.white);
      return;
    }

    isLoading.value = true;

    // Standardize Username and Auth Email
    String username = accountInput.toLowerCase();
    String email = accountInput;
    if (!accountInput.contains('@')) {
      email = '$username@quanlyphongtro.com';
    } else {
      username = accountInput.split('@').first.toLowerCase();
    }

    try {
      String uid = '';

      // 1. Kiểm tra xem Username/Email đã tồn tại trong Firestore chưa
      final existingUser = await _firestore
          .collection('admins')
          .where('username', isEqualTo: username)
          .limit(1)
          .get();

      final existingEmail = await _firestore
          .collection('admins')
          .where('email', isEqualTo: email)
          .limit(1)
          .get();

      if (existingUser.docs.isNotEmpty || existingEmail.docs.isNotEmpty) {
        Get.snackbar("Lỗi đăng ký", "Tên đăng nhập / Email '$accountInput' đã tồn tại. Vui lòng chọn tên khác.",
            backgroundColor: Colors.redAccent, colorText: Colors.white);
        isLoading.value = false;
        return;
      }

      // 2. Thử tạo tài khoản qua Firebase Auth
      try {
        final userCredential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );
        uid = userCredential.user!.uid;
      } on FirebaseAuthException catch (e) {
        if (e.code == 'email-already-in-use') {
          Get.snackbar("Lỗi đăng ký", "Tên đăng nhập / Email này đã được sử dụng.",
              backgroundColor: Colors.redAccent, colorText: Colors.white);
          isLoading.value = false;
          return;
        } else if (e.code == 'weak-password') {
          Get.snackbar("Lỗi đăng ký", "Mật khẩu quá yếu. Vui lòng chọn mật khẩu từ 6 ký tự trở lên.",
              backgroundColor: Colors.redAccent, colorText: Colors.white);
          isLoading.value = false;
          return;
        } else {
          print("Firebase Auth notice [${e.code}]: ${e.message}. Using Direct Firestore Admin registration.");
          uid = _firestore.collection('admins').doc().id;
        }
      } catch (e) {
        uid = _firestore.collection('admins').doc().id;
      }

      if (uid.isEmpty) {
        uid = _firestore.collection('admins').doc().id;
      }

      // 3. Lưu hồ sơ Chủ trọ vào Firestore
      await _firestore.collection('admins').doc(uid).set({
        'id': uid,
        'username': username,
        'email': email,
        'password': password,
        'fullName': fullName,
        'phone': phone,
        'houseName': houseName,
        'address': address,
        'bankId': selectedBankId.value,
        'accountNo': accountNo,
        'accountName': accountName,
        'createdAt': FieldValue.serverTimestamp(),
      });

      // 4. Đăng nhập Admin
      _authService.loginAsAdmin(uid);

      Get.offAllNamed(Paths.HOME);
      Get.snackbar(
        "Thành công",
        "Đăng ký tài khoản Chủ trọ thành công! Chào mừng $fullName",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green,
        colorText: Colors.white,
      );
    } catch (e) {
      Get.snackbar("Lỗi đăng ký", "Không thể đăng ký: $e",
          backgroundColor: Colors.redAccent, colorText: Colors.white);
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    fullNameController.dispose();
    phoneController.dispose();
    houseNameController.dispose();
    addressController.dispose();
    accountNoController.dispose();
    accountNameController.dispose();
    super.onClose();
  }
}
