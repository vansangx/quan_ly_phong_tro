import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/vietqr_helper.dart';
import '../../../data/services/auth_service.dart';
import '../controllers/bill_detail_controller.dart';

class BillDetailView extends GetView<BillDetailController> {
  const BillDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final authService = Get.find<AuthService>();
    final isAdmin = authService.userRole.value == UserRole.admin;
    final now = DateTime.now();
    final transferContent = VietQRHelper.formatTransferContent(
      controller.room.roomNumber,
      month: now.month,
      year: now.year,
    );

    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: const Text('Chi tiết báo phí', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        backgroundColor: Colors.blue,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Card(
          elevation: 4,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Center(
                  child: Column(
                    children: [
                      const Text('QUẢN LÝ PHÒNG TRỌ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      const Text('Địa chỉ: 1170 Lê Hồng Phong, phường Thủ Dầu Một, Thành phố Hồ Chí Minh', style: TextStyle(fontSize: 12)),
                      const Text('Liên hệ: 090 123 4567', style: TextStyle(fontSize: 12)),
                      const SizedBox(height: 20),
                      const Text('THÔNG BÁO CHI PHÍ', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.blue)),
                      const SizedBox(height: 4),
                      Text('Ngày phát hành: ${AppFormatters.formatDate(now)}', style: const TextStyle(fontStyle: FontStyle.italic, fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
                const SizedBox(height: 24),

                // Tenant Info
                _buildInfoRow('Người thuê:', controller.room.tenantName ?? 'Chưa có tên'),
                _buildInfoRow('Điện thoại:', controller.room.tenantPhone ?? 'Chưa có SĐT'),
                _buildInfoRow('Số phòng:', controller.room.roomNumber, isBold: true),
                const SizedBox(height: 16),
                const Text('==========================================', style: TextStyle(color: Colors.grey)),

                // Service Details
                const SizedBox(height: 12),
                _buildServiceHeader('DỊCH VỤ', 'THÀNH TIỀN'),
                const Divider(),

                // Tiền điện
                _buildServiceDetail(
                  'Tiền điện (${controller.room.oldElectricity} -> ${controller.room.newElectricity})',
                  '${controller.room.newElectricity - controller.room.oldElectricity} x ${AppFormatters.formatCurrency(controller.electricityRate)}',
                  AppFormatters.formatCurrency(controller.electricityTotal),
                ),
                
                // Tiền nước
                _buildServiceDetail(
                  'Tiền nước',
                  '1 người x ${AppFormatters.formatCurrency(controller.waterRatePerPerson)}',
                  AppFormatters.formatCurrency(controller.waterTotal),
                ),

                // Các dịch vụ khác
                _buildServiceDetail('Internet', 'Cố định', AppFormatters.formatCurrency(controller.internetRate)),
                _buildServiceDetail('Giặt sấy', 'Cố định', AppFormatters.formatCurrency(controller.laundryRate)),
                _buildServiceDetail('Gửi xe', '1 xe', AppFormatters.formatCurrency(controller.parkingTotal)),
                
                // Tiền phòng
                _buildServiceDetail('Tiền phòng', 'Hàng tháng', AppFormatters.formatCurrency(controller.room.price)),

                // KHU VỰC ẢNH MINH CHỨNG ĐỒNG HỒ ĐIỆN / NƯỚC
                _buildMeterProofSection(context),

                const SizedBox(height: 12),
                const Text('==========================================', style: TextStyle(color: Colors.grey)),
                
                // Total
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('TỔNG THANH TOÁN', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                      Text(
                        AppFormatters.formatCurrency(controller.totalBillAmount),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.red),
                      ),
                    ],
                  ),
                ),
                const Text('==========================================', style: TextStyle(color: Colors.grey)),

                // Payment Info
                const SizedBox(height: 20),
                const Text('Thông tin chuyển khoản (VietQR):', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15)),
                const SizedBox(height: 6),
                _buildPaymentInfoRow('Chủ TK:', AppConstants.accountName),
                _buildPaymentInfoRow('Ngân hàng:', AppConstants.bankName),
                _buildPaymentInfoRow('Số tài khoản:', AppConstants.accountNo),
                _buildPaymentInfoRow('Nội dung CK:', transferContent, isHighlighted: true),
                
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: controller.payInvoice,
                    icon: const Icon(Icons.qr_code_2),
                    label: const Text('Xem mã VietQR để thanh toán'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.indigo,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
                const Center(
                  child: Text('Cảm ơn quý khách!', style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey)),
                ),
              ],
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: isAdmin ? controller.saveAndSendInvoice : controller.payInvoice,
          style: ElevatedButton.styleFrom(
            backgroundColor: isAdmin ? Colors.blue : Colors.green,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Text(
            isAdmin ? 'Lưu và gửi hoá đơn đến khách hàng' : 'Thanh toán qua VietQR',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
        ),
      ),
    );
  }

  Widget _buildMeterProofSection(BuildContext context) {
    final elecUrl = controller.room.electricityMeterPhotoUrl;
    final waterUrl = controller.room.waterMeterPhotoUrl;

    if ((elecUrl == null || elecUrl.isEmpty) && (waterUrl == null || waterUrl.isEmpty)) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        const Text('Ảnh minh chứng đồng hồ chốt sổ:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: Colors.indigo)),
        const SizedBox(height: 8),
        Row(
          children: [
            if (elecUrl != null && elecUrl.isNotEmpty)
              Expanded(
                child: _buildProofThumbnail(
                  context: context,
                  title: 'Đồng hồ điện',
                  imageUrl: elecUrl,
                ),
              ),
            if (elecUrl != null && elecUrl.isNotEmpty && waterUrl != null && waterUrl.isNotEmpty)
              const SizedBox(width: 12),
            if (waterUrl != null && waterUrl.isNotEmpty)
              Expanded(
                child: _buildProofThumbnail(
                  context: context,
                  title: 'Đồng hồ nước',
                  imageUrl: waterUrl,
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildProofThumbnail({
    required BuildContext context,
    required String title,
    required String imageUrl,
  }) {
    return GestureDetector(
      onTap: () => _showFullImageDialog(context, title, imageUrl),
      child: Container(
        height: 100,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.indigo.shade200),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Image.network(
              imageUrl,
              height: 100,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                color: Colors.black.withOpacity(0.6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(title, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                    const Icon(Icons.zoom_in, color: Colors.white, size: 14),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFullImageDialog(BuildContext context, String title, String imageUrl) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppBar(
              title: Text(title, style: const TextStyle(color: Colors.white, fontSize: 16)),
              backgroundColor: Colors.transparent,
              elevation: 0,
              leading: IconButton(
                icon: const Icon(Icons.close, color: Colors.white),
                onPressed: () => Get.back(),
              ),
            ),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(imageUrl, fit: BoxFit.contain),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPaymentInfoRow(String label, String value, {bool isHighlighted = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        children: [
          SizedBox(
            width: 110,
            child: Text(label, style: TextStyle(color: isHighlighted ? Colors.indigo : Colors.grey.shade700, fontWeight: isHighlighted ? FontWeight.bold : FontWeight.normal)),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontWeight: isHighlighted ? FontWeight.bold : FontWeight.w600,
                color: isHighlighted ? Colors.indigo.shade900 : Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isBold = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(width: 100, child: Text(label, style: const TextStyle(color: Colors.grey))),
          Expanded(
            child: Text(
              value,
              style: TextStyle(fontWeight: isBold ? FontWeight.bold : FontWeight.normal),
              overflow: TextOverflow.ellipsis,
              maxLines: 1,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildServiceHeader(String left, String right) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(left, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
        Text(right, style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue)),
      ],
    );
  }

  Widget _buildServiceDetail(String title, String subtitle, String price) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis),
                Text(subtitle, style: const TextStyle(fontSize: 11, color: Colors.grey), overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(price, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
