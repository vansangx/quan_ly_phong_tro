import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../data/models/room_model.dart';
import '../controllers/home_controller.dart';
import '../../../routes/app_routes.dart';
import '../../../data/services/auth_service.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  Color _getStatusColor(RoomStatus status) {
    switch (status) {
      case RoomStatus.rented:
        return Colors.redAccent;
      case RoomStatus.available:
        return Colors.green;
      case RoomStatus.maintenance:
        return Colors.orange;
    }
  }

  String _getStatusText(RoomStatus status) {
    switch (status) {
      case RoomStatus.rented:
        return 'Đã thuê';
      case RoomStatus.available:
        return 'Trống';
      case RoomStatus.maintenance:
        return 'Bảo trì';
    }
  }

  void _showAddRoomDialog() {
    final suggestedRoomName = controller.nextSuggestedRoomNumber;
    final roomNumberController = TextEditingController(text: suggestedRoomName);
    final priceController = TextEditingController();

    Get.dialog(
      AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Thêm Phòng Mới', style: TextStyle(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: roomNumberController,
              decoration: const InputDecoration(
                labelText: 'Số/Tên phòng (bắt đầu P.)',
                prefixIcon: Icon(Icons.meeting_room),
                border: OutlineInputBorder(),
                hintText: 'VD: P.101',
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: priceController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Giá thuê (VNĐ)',
                prefixIcon: Icon(Icons.attach_money),
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Hủy')),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
            onPressed: () async {
              final roomNumber = roomNumberController.text.trim();
              final rawPrice = priceController.text.trim().replaceAll('.', '').replaceAll(',', '');

              if (roomNumber.isEmpty) {
                Get.snackbar("Cảnh báo", "Vui lòng nhập số/tên phòng!",
                    backgroundColor: Colors.orange, colorText: Colors.white);
                return;
              }

              final price = double.tryParse(rawPrice);
              if (price == null || price <= 0) {
                Get.snackbar("Cảnh báo", "Vui lòng nhập giá thuê hợp lệ!",
                    backgroundColor: Colors.orange, colorText: Colors.white);
                return;
              }

              final success = await controller.addRoom(roomNumber, price);
              if (success) {
                Get.back();
              }
            },
            child: const Text('Thêm phòng'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: const Text('Quản Lý Phòng Trọ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.indigo,
        elevation: 0,
        centerTitle: true,
        actions: [
          Obx(() {
            final count = controller.pendingRepairCount.value;
            return Stack(
              alignment: Alignment.center,
              children: [
                IconButton(
                  onPressed: () => Get.toNamed(Routes.REPAIR_REQUEST),
                  icon: const Icon(Icons.build_circle_outlined, color: Colors.white),
                  tooltip: "Quản lý Báo cáo sự cố",
                ),
                if (count > 0)
                  Positioned(
                    right: 6,
                    top: 6,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.redAccent,
                        shape: BoxShape.circle,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 16,
                        minHeight: 16,
                      ),
                      child: Text(
                        '$count',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
              ],
            );
          }),
          IconButton(
            onPressed: () => Get.toNamed(Routes.DASHBOARD),
            icon: const Icon(Icons.insert_chart_outlined, color: Colors.white),
            tooltip: "Báo cáo & Thống kê",
          ),
          IconButton(
            onPressed: () => Get.find<AuthService>().logout(),
            icon: const Icon(Icons.logout, color: Colors.white),
          )
        ],
      ),
      body: Obx(() => Column(
        children: [
          // --- BẢNG THỐNG KÊ TỔNG QUAN ---
          InkWell(
            onTap: () => Get.toNamed(Routes.DASHBOARD),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              decoration: const BoxDecoration(
                color: Colors.indigo,
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(20),
                  bottomRight: Radius.circular(20),
                ),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      Expanded(child: _buildStatItem('Tổng phòng', '${controller.totalRooms}', Colors.white)),
                      Expanded(child: _buildStatItem('Đã thuê', '${controller.rentedCount}', Colors.redAccent.shade100)),
                      Expanded(child: _buildStatItem('Phòng trống', '${controller.availableCount}', Colors.greenAccent.shade100)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Xem Báo cáo Doanh thu & Công nợ", style: TextStyle(color: Colors.white70, fontSize: 11, fontStyle: FontStyle.italic)),
                      SizedBox(width: 4),
                      Icon(Icons.arrow_forward, color: Colors.white70, size: 12),
                    ],
                  ),
                ],
              ),
            ),
          ),

          // --- BỘ LỌC DANH SÁCH ---
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: [
                _buildFilterChip('Tất cả', -1),
                _buildFilterChip('Đã thuê (${controller.rentedCount})', 0),
                _buildFilterChip('Phòng trống (${controller.availableCount})', 1),
              ],
            ),
          ),

          // --- DANH SÁCH PHÒNG (GRID VIEW) ---
          Expanded(
            child: controller.filteredRooms.isEmpty
                ? const Center(child: Text('Không có phòng nào trong danh mục này', style: TextStyle(color: Colors.grey)))
                : GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                maxCrossAxisExtent: 220,
                childAspectRatio: 0.88,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
              ),
              itemCount: controller.filteredRooms.length,
              itemBuilder: (context, index) {
                final room = controller.filteredRooms[index];
                final statusColor = _getStatusColor(room.status);

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => Get.toNamed(Routes.ROOM_DETAIL, arguments: room),
                  child: Card(
                    elevation: 2,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: statusColor.withOpacity(0.3), width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Tên phòng & Trạng thái
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(
                                  room.roomNumber,
                                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              const SizedBox(width: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                decoration: BoxDecoration(
                                  color: statusColor.withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Text(
                                  _getStatusText(room.status),
                                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 11),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),

                          // Giá thuê
                          Text(
                            '${room.price.toStringAsFixed(0)} đ/tháng',
                            style: TextStyle(color: Colors.indigo.shade700, fontWeight: FontWeight.w600, fontSize: 13),
                          ),
                          const Divider(height: 16),

                          // Người thuê
                          Row(
                            children: [
                              Icon(Icons.person_outline, size: 16, color: room.tenantName != null ? Colors.black87 : Colors.indigo),
                              const SizedBox(width: 4),
                              Expanded(
                                child: room.tenantName != null
                                    ? Text(
                                        room.tenantName!,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w500,
                                          color: Colors.black87,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      )
                                    : InkWell(
                                        onTap: () => Get.toNamed(Routes.CREATE_CONTRACT, arguments: room),
                                        child: const Text(
                                          'Tạo hợp đồng',
                                          style: TextStyle(
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.indigo,
                                            decoration: TextDecoration.underline,
                                          ),
                                        ),
                                      ),
                              ),
                            ],
                          ),
                          const Spacer(),

                          // Tổng hóa đơn dự kiến
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Tổng hóa đơn:', style: TextStyle(fontSize: 10, color: Colors.grey)),
                                Text(
                                  '${room.calculateTotal().toStringAsFixed(0)} đ',
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.indigo),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      )),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddRoomDialog,
        backgroundColor: Colors.indigo,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text('Thêm phòng', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }

  // Widget Thống kê
  Widget _buildStatItem(String label, String value, Color color) {
    return Column(
      children: [
        Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.white70)),
      ],
    );
  }

  // Widget Chip lọc
  Widget _buildFilterChip(String label, int filterIndex) {
    final isSelected = controller.selectedFilter.value == filterIndex;
    return Padding(
      padding: const EdgeInsets.only(right: 6.0),
      child: ChoiceChip(
        label: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 12)),
        selected: isSelected,
        selectedColor: Colors.indigo,
        backgroundColor: Colors.white,
        onSelected: (selected) {
          controller.selectedFilter.value = selected ? filterIndex : -1;
        },
      ),
    );
  }
}
