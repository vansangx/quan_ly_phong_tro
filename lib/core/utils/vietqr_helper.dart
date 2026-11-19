import '../constants/app_constants.dart';

class VietQRHelper {
  /// Sinh nội dung chuyển khoản theo cấu trúc: [Mã_Phòng] [Tháng/Năm]
  /// Ví dụ: "101 03/2025" hoặc "P102 03/2025"
  static String formatTransferContent(String roomNumber, {int? month, int? year}) {
    final now = DateTime.now();
    final m = month ?? now.month;
    final y = year ?? now.year;

    final formattedMonth = m.toString().padLeft(2, '0');
    final formattedMonthYear = '$formattedMonth/$y';

    // Xử lý mã phòng gọn gàng
    String cleanRoom = roomNumber.trim();
    if (cleanRoom.toLowerCase().startsWith('phòng')) {
      cleanRoom = cleanRoom.substring(5).trim();
    } else if (cleanRoom.toLowerCase().startsWith('phong')) {
      cleanRoom = cleanRoom.substring(5).trim();
    }

    if (cleanRoom.isEmpty) {
      cleanRoom = roomNumber.trim();
    }

    return '$cleanRoom $formattedMonthYear';
  }

  /// Sinh link ảnh VietQR động từ dịch vụ VietQR (img.vietqr.io)
  static String buildVietQrUrl({
    String? bankId,
    String? accountNo,
    String? accountName,
    required double amount,
    required String transferContent,
    String? template,
  }) {
    final bId = bankId ?? AppConstants.bankId;
    final accNo = accountNo ?? AppConstants.accountNo;
    final accName = accountName ?? AppConstants.accountName;
    final tpl = template ?? AppConstants.vietQrTemplate;
    final int intAmount = amount.round();

    final encodedContent = Uri.encodeComponent(transferContent);
    final encodedName = Uri.encodeComponent(accName);

    return 'https://img.vietqr.io/image/$bId-$accNo-$tpl.png?amount=$intAmount&addInfo=$encodedContent&accountName=$encodedName';
  }
}
