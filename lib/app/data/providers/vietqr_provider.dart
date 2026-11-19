import 'package:get/get.dart';
import '../../../core/constants/app_constants.dart';
import '../../../core/utils/vietqr_helper.dart';

class VietQrProvider extends GetConnect {
  final String _baseUrl = 'https://api.vietqr.io/v2';

  /// Sinh mã QR qua VietQR API POST
  Future<Response> generateQR(Map<String, dynamic> data) {
    return post('$_baseUrl/generate', data);
  }

  /// Sinh link ảnh VietQR động chuẩn dạng https://img.vietqr.io
  String generateQuickQrUrl({
    required String roomNumber,
    required double amount,
    int? month,
    int? year,
    String? bankId,
    String? accountNo,
    String? accountName,
  }) {
    final transferContent = VietQRHelper.formatTransferContent(roomNumber, month: month, year: year);
    return VietQRHelper.buildVietQrUrl(
      bankId: bankId ?? AppConstants.bankId,
      accountNo: accountNo ?? AppConstants.accountNo,
      accountName: accountName ?? AppConstants.accountName,
      amount: amount,
      transferContent: transferContent,
    );
  }
}
