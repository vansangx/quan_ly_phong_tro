import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/utils/formatters.dart';
import '../controllers/payment_qr_controller.dart';

class PaymentQRView extends GetView<PaymentQrController> {
  final String? roomNumber;
  final double? amount;

  const PaymentQRView({super.key, this.roomNumber, this.amount});

  @override
  Widget build(BuildContext context) {
    // Nếu có truyền prop trực tiếp vào constructor thì cập nhật controller nếu controller chưa có
    if (roomNumber != null && controller.roomNumber.value.isEmpty) {
      controller.roomNumber.value = roomNumber!;
    }
    if (amount != null && controller.amount.value == 0) {
      controller.amount.value = amount!;
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: Obx(() => Text(
              'Thanh toán VietQR - Phòng ${controller.roomNumber.value}',
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18),
            )),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            tooltip: 'Chia sẻ thông tin',
            onPressed: controller.sharePaymentInfo,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // CARD CHỨA MÃ QR VÀ THÔNG TIN
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    // Badge Header
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.indigo.shade50,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: Colors.indigo.shade200),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.qr_code_2, color: Colors.indigo, size: 20),
                          SizedBox(width: 6),
                          Text(
                            "Mã VietQR Tự Động Sinh",
                            style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold, fontSize: 13),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // VietQR Image
                    Obx(() {
                      final url = controller.qrUrl;
                      return Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.all(8.0),
                        child: Image.network(
                          url,
                          height: 310,
                          fit: BoxFit.contain,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              height: 310,
                              width: 310,
                              alignment: Alignment.center,
                              child: const Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(),
                                  SizedBox(height: 12),
                                  Text("Đang tạo mã VietQR...", style: TextStyle(color: Colors.grey, fontSize: 13)),
                                ],
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) => Container(
                            height: 200,
                            alignment: Alignment.center,
                            child: const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.error_outline, color: Colors.red, size: 40),
                                SizedBox(height: 8),
                                Text(
                                  'Không thể tải mã QR VietQR.\nVui lòng kiểm tra kết nối mạng.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(color: Colors.grey, fontSize: 13),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }),
                    const SizedBox(height: 20),

                    const Text(
                      'Quét mã trên ứng dụng ngân hàng để tự động điền đúng số tiền & nội dung chuyển khoản',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey, fontSize: 12, fontStyle: FontStyle.italic),
                    ),
                    const Divider(height: 32),

                    // THÔNG TIN CHUYỂN KHOẢN CHI TIẾT
                    _buildDetailTile(
                      icon: Icons.account_balance,
                      label: 'Ngân hàng',
                      value: controller.bankName.value,
                    ),
                    _buildDetailTile(
                      icon: Icons.person,
                      label: 'Chủ tài khoản',
                      value: controller.accountName.value,
                    ),
                    Obx(() => _buildDetailTile(
                          icon: Icons.credit_card,
                          label: 'Số tài khoản',
                          value: controller.accountNo.value,
                          isCopyable: true,
                          onCopy: controller.copyAccountNo,
                        )),
                    Obx(() => _buildDetailTile(
                          icon: Icons.monetization_on,
                          label: 'Số tiền cần trả',
                          value: AppFormatters.formatCurrency(controller.amount.value),
                          valueColor: Colors.red.shade700,
                          isBold: true,
                          isCopyable: true,
                          onCopy: controller.copyAmount,
                        )),
                    Obx(() => _buildDetailTile(
                          icon: Icons.edit_note,
                          label: 'Nội dung chuyển khoản',
                          value: controller.transferContent,
                          valueColor: Colors.indigo.shade800,
                          isBold: true,
                          isHighlight: true,
                          isCopyable: true,
                          onCopy: controller.copyTransferContent,
                        )),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // NÚT THAO TÁC NHANH
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: controller.copyAccountNo,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Sao chép STK'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.indigo,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: controller.copyTransferContent,
                    icon: const Icon(Icons.copy, size: 18),
                    label: const Text('Sao chép Nội dung'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: double.infinity,
              child: TextButton.icon(
                onPressed: controller.copyAllInfo,
                icon: const Icon(Icons.assignment, size: 18),
                label: const Text('Sao chép toàn bộ thông tin thanh toán'),
                style: TextButton.styleFrom(
                  foregroundColor: Colors.grey.shade800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailTile({
    required IconData icon,
    required String label,
    required String value,
    Color? valueColor,
    bool isBold = false,
    bool isHighlight = false,
    bool isCopyable = false,
    VoidCallback? onCopy,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Container(
        padding: isHighlight ? const EdgeInsets.all(10.0) : EdgeInsets.zero,
        decoration: isHighlight
            ? BoxDecoration(
                color: Colors.amber.shade50,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: Colors.amber.shade300),
              )
            : null,
        child: Row(
          children: [
            Icon(icon, size: 20, color: isHighlight ? Colors.amber.shade900 : Colors.indigo),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: isBold || isHighlight ? FontWeight.bold : FontWeight.w500,
                      color: valueColor ?? Colors.black87,
                    ),
                  ),
                ],
              ),
            ),
            if (isCopyable)
              IconButton(
                icon: const Icon(Icons.copy, size: 18, color: Colors.grey),
                tooltip: 'Sao chép',
                onPressed: onCopy,
              ),
          ],
        ),
      ),
    );
  }
}
