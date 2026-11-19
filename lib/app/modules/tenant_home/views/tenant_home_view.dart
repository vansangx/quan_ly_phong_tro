import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../core/utils/contract_helper.dart';
import '../../../routes/app_routes.dart';
import '../controllers/tenant_home_controller.dart';

class TenantHomeView extends GetView<TenantHomeController> {
  const TenantHomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cổng Thông Tin Người Thuê"),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: controller.logout,
            icon: const Icon(Icons.logout),
          )
        ],
      ),
      body: Obx(() {
        final room = controller.room.value;
        if (room == null) return const Center(child: CircularProgressIndicator());

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Card(
                color: Colors.indigo,
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        radius: 30,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person, color: Colors.indigo, size: 35),
                      ),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Xin chào, ${room.tenantName ?? 'Người thuê'}!",
                            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          Text(
                            "Phòng ${room.roomNumber}",
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      )
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              const Text("Thông báo mới nhất", style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 12),
              _buildActionCard(
                context,
                "Hóa đơn tháng gần nhất",
                "Xem chi tiết các khoản phí dịch vụ",
                Icons.receipt_long,
                Colors.orange,
                onTap: () => Get.toNamed(Routes.BILL_DETAIL, arguments: room),
              ),
              _buildActionCard(
                context,
                "Hợp đồng thuê nhà",
                "Xem thông tin cam kết và điều khoản",
                Icons.description,
                Colors.blue,
                onTap: () => _showContract(room),
              ),
              _buildActionCard(
                context,
                "Gửi yêu cầu sửa chữa",
                "Báo cáo hư hỏng điện, nước, v.v.",
                Icons.build,
                Colors.teal,
                onTap: () => Get.toNamed(Routes.REPAIR_REQUEST),
              ),
            ],
          ),
        );
      }),
    );
  }

  void _showContract(room) {
    final content = ContractHelper.generateContractContent(room);
    Get.dialog(
      Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text("Hợp Đồng Thuê Nhà", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                  IconButton(onPressed: () => Get.back(), icon: const Icon(Icons.close)),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Text(content, style: const TextStyle(fontFamily: 'Courier', fontSize: 13)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final file = await ContractHelper.generateWordContract(room);
                        await Share.shareXFiles([XFile(file.path)], text: 'Hợp đồng thuê phòng ${room.roomNumber}');
                      },
                      icon: const Icon(Icons.description),
                      label: const Text("Xuất Word"),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Get.back(),
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
                      child: const Text("Đóng"),
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildActionCard(BuildContext context, String title, String subtitle, IconData icon, Color color, {VoidCallback? onTap}) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.1),
          child: Icon(icon, color: color),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
