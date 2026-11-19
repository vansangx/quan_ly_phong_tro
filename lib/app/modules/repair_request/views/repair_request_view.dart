import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/utils/formatters.dart';
import '../controllers/repair_request_controller.dart';

class RepairRequestView extends GetView<RepairRequestController> {
  const RepairRequestView({super.key});

  @override
  Widget build(BuildContext context) {
    if (controller.isAdmin) {
      return _buildAdminView(context);
    } else {
      return _buildTenantView(context);
    }
  }

  // --- MÀN HÌNH QUẢN LÝ DÀNH CHO ADMIN ---
  Widget _buildAdminView(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: const Text("Quản lý Báo cáo sự cố", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Column(
        children: [
          // Thanh lọc trạng thái
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Obx(() => Row(
              children: [
                _buildStatusFilterChip('Tất cả', 'all', controller.adminRequests.length),
                _buildStatusFilterChip(
                  'Chờ xử lý',
                  'pending',
                  controller.adminRequests
                      .where((d) => (d.data() as Map<String, dynamic>)['status'] == 'pending')
                      .length,
                ),
                _buildStatusFilterChip(
                  'Đang xử lý',
                  'in_progress',
                  controller.adminRequests
                      .where((d) => (d.data() as Map<String, dynamic>)['status'] == 'in_progress')
                      .length,
                ),
                _buildStatusFilterChip(
                  'Đã hoàn thành',
                  'completed',
                  controller.adminRequests
                      .where((d) => (d.data() as Map<String, dynamic>)['status'] == 'completed')
                      .length,
                ),
              ],
            )),
          ),

          // Danh sách sự cố
          Expanded(
            child: Obx(() {
              final requests = controller.filteredAdminRequests;
              if (requests.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.handyman_outlined, size: 64, color: Colors.grey.shade400),
                      const SizedBox(height: 12),
                      Text(
                        "Không có báo cáo sự cố nào",
                        style: TextStyle(color: Colors.grey.shade600, fontSize: 16),
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: requests.length,
                itemBuilder: (context, index) {
                  final doc = requests[index];
                  final data = doc.data() as Map<String, dynamic>;
                  final id = doc.id;
                  final roomNumber = data['roomNumber'] ?? '---';
                  final tenantName = data['tenantName'] ?? 'Khách thuê';
                  final category = data['category'] ?? 'Khác';
                  final description = data['description'] ?? '';
                  final imageUrl = data['imageUrl'] as String?;
                  final status = data['status'] ?? 'pending';
                  final createdAt = data['createdAt'] as Timestamp?;

                  String dateStr = 'Mới gửi';
                  if (createdAt != null) {
                    dateStr = AppFormatters.formatDate(createdAt.toDate());
                  }

                  return Card(
                    elevation: 2,
                    margin: const EdgeInsets.only(bottom: 12),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Header: Phòng & Trạng thái
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Row(
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: Colors.indigo.shade50,
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: Colors.indigo.shade200),
                                    ),
                                    child: Text(
                                      'Phòng $roomNumber',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: Colors.indigo.shade900,
                                        fontSize: 14,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Chip(
                                    label: Text(category, style: const TextStyle(fontSize: 11, color: Colors.black87)),
                                    padding: EdgeInsets.zero,
                                    visualDensity: VisualDensity.compact,
                                    backgroundColor: Colors.grey.shade100,
                                  ),
                                ],
                              ),
                              _buildStatusBadge(status),
                            ],
                          ),
                          const SizedBox(height: 10),

                          // Khách thuê & Ngày gửi
                          Row(
                            children: [
                              const Icon(Icons.person_outline, size: 16, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(tenantName, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              const Spacer(),
                              const Icon(Icons.access_time, size: 14, color: Colors.grey),
                              const SizedBox(width: 4),
                              Text(dateStr, style: TextStyle(color: Colors.grey.shade600, fontSize: 12)),
                            ],
                          ),
                          const Divider(height: 16),

                          // Nội dung mô tả
                          Text(
                            description,
                            style: const TextStyle(fontSize: 13, color: Colors.black87),
                          ),

                          // Ảnh đính kèm nếu có
                          if (imageUrl != null && imageUrl.isNotEmpty) ...[
                            const SizedBox(height: 12),
                            InkWell(
                              onTap: () => _showImageDialog(context, imageUrl),
                              child: Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      imageUrl,
                                      height: 140,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                      loadingBuilder: (context, child, progress) {
                                        if (progress == null) return child;
                                        return Container(
                                          height: 140,
                                          color: Colors.grey.shade200,
                                          child: const Center(child: CircularProgressIndicator()),
                                        );
                                      },
                                      errorBuilder: (context, error, stack) => Container(
                                        height: 140,
                                        color: Colors.grey.shade200,
                                        child: const Center(child: Icon(Icons.broken_image, color: Colors.grey)),
                                      ),
                                    ),
                                  ),
                                  Positioned(
                                    right: 8,
                                    bottom: 8,
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: Colors.black.withOpacity(0.6),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: const Row(
                                        children: [
                                          Icon(Icons.zoom_in, color: Colors.white, size: 14),
                                          SizedBox(width: 4),
                                          Text("Xem ảnh", style: TextStyle(color: Colors.white, fontSize: 11)),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          const Divider(height: 20),

                          // Nút thao tác
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                icon: const Icon(Icons.delete_outline, color: Colors.redAccent, size: 20),
                                tooltip: "Xóa yêu cầu",
                                onPressed: () => _confirmDeleteDialog(context, id),
                              ),
                              const Spacer(),
                              if (status == 'pending')
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  icon: const Icon(Icons.build_circle, size: 16),
                                  label: const Text("Tiếp nhận", style: TextStyle(fontSize: 12)),
                                  onPressed: () => controller.updateRequestStatus(id, 'in_progress'),
                                ),
                              if (status == 'pending') const SizedBox(width: 8),
                              if (status != 'completed')
                                ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green,
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                                  ),
                                  icon: const Icon(Icons.check_circle, size: 16),
                                  label: const Text("Hoàn thành", style: TextStyle(fontSize: 12)),
                                  onPressed: () => controller.updateRequestStatus(id, 'completed'),
                                ),
                              if (status == 'completed')
                                const Row(
                                  children: [
                                    Icon(Icons.check_circle, color: Colors.green, size: 18),
                                    SizedBox(width: 4),
                                    Text("Đã xử lý xong",
                                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                                  ],
                                ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusFilterChip(String label, String value, int count) {
    final isSelected = controller.selectedStatusFilter.value == value;
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ChoiceChip(
        label: Text('$label ($count)',
            style: TextStyle(
                color: isSelected ? Colors.white : Colors.black87,
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
        selected: isSelected,
        selectedColor: Colors.indigo,
        backgroundColor: Colors.white,
        onSelected: (selected) {
          if (selected) controller.selectedStatusFilter.value = value;
        },
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color bg;
    Color fg;
    String text;

    switch (status) {
      case 'in_progress':
        bg = Colors.blue.shade50;
        fg = Colors.blue.shade700;
        text = 'Đang xử lý';
        break;
      case 'completed':
        bg = Colors.green.shade50;
        fg = Colors.green.shade700;
        text = 'Hoàn thành';
        break;
      case 'pending':
      default:
        bg = Colors.orange.shade50;
        fg = Colors.orange.shade800;
        text = 'Chờ xử lý';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: fg.withOpacity(0.3)),
      ),
      child: Text(
        text,
        style: TextStyle(color: fg, fontWeight: FontWeight.bold, fontSize: 11),
      ),
    );
  }

  void _showImageDialog(BuildContext context, String imageUrl) {
    Get.dialog(
      Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(
                imageUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, loadingProgress) {
                  if (loadingProgress == null) return child;
                  return const SizedBox(
                    height: 250,
                    child: Center(child: CircularProgressIndicator()),
                  );
                },
              ),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 30),
              onPressed: () => Get.back(),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteDialog(BuildContext context, String id) {
    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: const Text("Xác nhận xóa"),
        content: const Text("Bạn có chắc chắn muốn xóa yêu cầu sửa chữa này không?"),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text("Hủy")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent, foregroundColor: Colors.white),
            onPressed: () {
              Get.back();
              controller.deleteRequest(id);
            },
            child: const Text("Xóa"),
          ),
        ],
      ),
    );
  }

  // --- MÀN HÌNH GỬI YÊU CẦU DÀNH CHO KHÁCH THUÊ ---
  Widget _buildTenantView(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: const Text("Gửi yêu cầu sửa chữa", style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.indigo,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(),
                const SizedBox(height: 20),
                _buildFormCard(),
              ],
            ),
          ),
          Obx(() => controller.isLoading.value
              ? Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: ElevatedButton(
          onPressed: controller.submitRequest,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 55),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: const Text("GỬI YÊU CẦU", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.teal.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.teal.shade100),
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline, color: Colors.teal.shade700),
          const SizedBox(width: 12),
          const Expanded(
            child: Text(
              "Bạn hãy mô tả chi tiết hư hỏng và tải kèm hình ảnh để chủ trọ nắm rõ tình hình nhé.",
              style: TextStyle(fontSize: 13, color: Colors.black87),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFormCard() {
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.grey.shade200),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Loại hạng mục *", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Obx(() => Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.grey.shade300),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: controller.selectedCategory.value,
                      items: controller.categories.map((String value) {
                        return DropdownMenuItem<String>(
                          value: value,
                          child: Text(value),
                        );
                      }).toList(),
                      onChanged: (val) => controller.selectedCategory.value = val!,
                    ),
                  ),
                )),
            const SizedBox(height: 20),
            const Text("Mô tả tình trạng *", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: controller.descriptionController,
              maxLines: 5,
              decoration: InputDecoration(
                hintText: "Ví dụ: Bóng đèn phòng khách bị cháy, Vòi nước bị rò rỉ...",
                hintStyle: TextStyle(color: Colors.grey.shade400, fontSize: 13),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
              ),
            ),
            const SizedBox(height: 20),
            const Text("Hình ảnh minh họa", style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            InkWell(
              onTap: controller.pickImage,
              child: Obx(() => Container(
                    height: 150,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                    ),
                    child: controller.imageFile.value != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: kIsWeb
                                ? Image.network(controller.imageFile.value!.path, fit: BoxFit.cover)
                                : Image.file(controller.imageFile.value!, fit: BoxFit.cover),
                          )
                        : Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: Colors.grey.shade400, size: 40),
                              const SizedBox(height: 8),
                              Text("Tải lên hình ảnh", style: TextStyle(color: Colors.grey.shade500)),
                            ],
                          ),
                  )),
            ),
          ],
        ),
      ),
    );
  }
}
