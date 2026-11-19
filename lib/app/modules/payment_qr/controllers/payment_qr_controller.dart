import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/vietqr_helper.dart';

class PaymentQrController extends GetxController {
  final roomNumber = ''.obs;
  final amount = 0.0.obs;
  final month = DateTime.now().month.obs;
  final year = DateTime.now().year.obs;

  final bankId = AppConstants.bankId.obs;
  final bankName = AppConstants.bankName.obs;
  final accountNo = AppConstants.accountNo.obs;
  final accountName = AppConstants.accountName.obs;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    if (args is Map) {
      roomNumber.value = args['roomNumber']?.toString() ?? args['roomName']?.toString() ?? '';
      amount.value = (args['amount'] is num) ? (args['amount'] as num).toDouble() : 0.0;
      if (args['month'] is int) month.value = args['month'];
      if (args['year'] is int) year.value = args['year'];
      if (args['bankId'] != null) bankId.value = args['bankId'].toString();
      if (args['bankName'] != null) bankName.value = args['bankName'].toString();
      if (args['accountNo'] != null) accountNo.value = args['accountNo'].toString();
      if (args['accountName'] != null) accountName.value = args['accountName'].toString();
    }
  }

  /// Cấu trúc nội dung chuyển khoản: [Mã_Phòng] [Tháng/Năm]
  String get transferContent => VietQRHelper.formatTransferContent(
        roomNumber.value,
        month: month.value,
        year: year.value,
      );

  /// URL sinh mã VietQR động
  String get qrUrl => VietQRHelper.buildVietQrUrl(
        bankId: bankId.value,
        accountNo: accountNo.value,
        accountName: accountName.value,
        amount: amount.value,
        transferContent: transferContent,
      );

  void copyAccountNo() {
    Clipboard.setData(ClipboardData(text: accountNo.value));
    Get.snackbar(
      "Thành công",
      "Đã sao chép số tài khoản: ${accountNo.value}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void copyTransferContent() {
    Clipboard.setData(ClipboardData(text: transferContent));
    Get.snackbar(
      "Thành công",
      "Đã sao chép nội dung chuyển khoản: $transferContent",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void copyAmount() {
    Clipboard.setData(ClipboardData(text: amount.value.round().toString()));
    Get.snackbar(
      "Thành công",
      "Đã sao chép số tiền: ${AppFormatters.formatCurrency(amount.value)}",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void copyAllInfo() {
    final info = '''
--- THÔNG TIN THANH TOÁN VIETQR ---
Phòng: ${roomNumber.value}
Ngân hàng: ${bankName.value}
Số tài khoản: ${accountNo.value}
Chủ tài khoản: ${accountName.value}
Số tiền: ${AppFormatters.formatCurrency(amount.value)}
Nội dung chuyển khoản: $transferContent
-----------------------------------
''';
    Clipboard.setData(ClipboardData(text: info.trim()));
    Get.snackbar(
      "Thành công",
      "Đã sao chép toàn bộ thông tin thanh toán!",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.green.shade700,
      colorText: Colors.white,
      duration: const Duration(seconds: 2),
    );
  }

  void sharePaymentInfo() {
    final info = '''
Thanh toán tiền phòng ${roomNumber.value} (${month.value.toString().padLeft(2, '0')}/${year.value}):
- Ngân hàng: ${bankName.value}
- STK: ${accountNo.value}
- Chủ TK: ${accountName.value}
- Số tiền: ${AppFormatters.formatCurrency(amount.value)}
- Nội dung CK: $transferContent

Link QR VietQR: $qrUrl
''';
    Share.share(info.trim(), subject: 'Thanh toán tiền phòng ${roomNumber.value}');
  }
}
