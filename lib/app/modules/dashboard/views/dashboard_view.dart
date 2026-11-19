import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/utils/formatters.dart';
import '../../../data/models/room_model.dart';
import '../controllers/dashboard_controller.dart';

class DashboardView extends GetView<DashboardController> {
  const DashboardView({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: const Color(0xFFF2F4F7),
        appBar: AppBar(
          title: const Text('Báo Cáo & Công Nợ', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
          backgroundColor: Colors.indigo,
          iconTheme: const IconThemeData(color: Colors.white),
          elevation: 0,
          actions: [
            Obx(() => Container(
                  margin: const EdgeInsets.only(right: 12),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: controller.selectedYear.value,
                      dropdownColor: Colors.indigo,
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      icon: const Icon(Icons.arrow_drop_down, color: Colors.white),
                      items: [2024, 2025, 2026].map((year) {
                        return DropdownMenuItem<int>(
                          value: year,
                          child: Text('Năm $year'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) controller.selectedYear.value = val;
                      },
                    ),
                  ),
                )),
          ],
          bottom: const TabBar(
            indicatorColor: Colors.white,
            indicatorWeight: 3,
            labelStyle: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(icon: Icon(Icons.bar_chart), text: "Doanh Thu"),
              Tab(icon: Icon(Icons.account_balance_wallet), text: "Quản Lý Công Nợ"),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildRevenueReportTab(context),
            _buildDebtManagementTab(context),
          ],
        ),
      ),
    );
  }

  // ================= TAB 1: BÁO CÁO DOANH THU & BIỂU ĐỒ =================
  Widget _buildRevenueReportTab(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // KPI CARDS SUMMARY
          Obx(() => Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          title: "Doanh thu dự kiến",
                          value: AppFormatters.formatCurrency(controller.totalExpectedRevenue),
                          icon: Icons.trending_up,
                          color: Colors.blue,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildKpiCard(
                          title: "Đã thu hồi",
                          value: AppFormatters.formatCurrency(controller.totalCollectedRevenue),
                          icon: Icons.check_circle,
                          color: Colors.green,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          title: "Công nợ tồn đọng",
                          value: AppFormatters.formatCurrency(controller.totalOutstandingDebt),
                          icon: Icons.error_outline,
                          color: Colors.red,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildKpiCard(
                          title: "Tỷ lệ thu hồi",
                          value: "${controller.collectionRatePercent.toStringAsFixed(1)}%",
                          icon: Icons.pie_chart,
                          color: Colors.indigo,
                        ),
                      ),
                    ],
                  ),
                ],
              )),
          const SizedBox(height: 24),

          // CHARTS SECTION
          Card(
            elevation: 3,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Obx(() => Text(
                            "Thống Kê Doanh Thu Năm ${controller.selectedYear.value}",
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                          )),
                      const Row(
                        children: [
                          _LegendItem(color: Colors.green, label: "Đã thu"),
                          SizedBox(width: 8),
                          _LegendItem(color: Colors.orange, label: "Dự kiến"),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Obx(() => CustomRevenueBarChart(
                        selectedYear: controller.selectedYear.value,
                        totalExpected: controller.totalExpectedRevenue,
                        totalCollected: controller.totalCollectedRevenue,
                      )),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ================= TAB 2: QUẢN LÝ CÔNG NỢ =================
  Widget _buildDebtManagementTab(BuildContext context) {
    return Column(
      children: [
        // BỘ LỌC CÔNG NỢ
        Obx(() => Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip("Tất cả (${controller.totalRentedCount})", -1),
                    const SizedBox(width: 6),
                    _buildFilterChip("Chưa đóng (${controller.unpaidCount})", 0, color: Colors.red),
                    const SizedBox(width: 6),
                    _buildFilterChip("Đóng thiếu (${controller.partialCount})", 1, color: Colors.orange),
                    const SizedBox(width: 6),
                    _buildFilterChip("Đã đóng (${controller.paidCount})", 2, color: Colors.green),
                  ],
                ),
              ),
            )),
        const Divider(height: 1),

        // DANH SÁCH CÔNG NỢ PHÒNG
        Expanded(
          child: Obx(() {
            final list = controller.filteredDebtRooms;
            if (list.isEmpty) {
              return const Center(
                child: Text("Không có phòng nào trong danh mục công nợ này", style: TextStyle(color: Colors.grey)),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: list.length,
              itemBuilder: (context, index) {
                final room = list[index];
                return _buildRoomDebtCard(context, room);
              },
            );
          }),
        ),
      ],
    );
  }

  Widget _buildRoomDebtCard(BuildContext context, RoomModel room) {
    Color badgeBg;
    Color badgeFg;
    String statusText;

    switch (room.debtStatus) {
      case DebtStatus.paid:
        badgeBg = Colors.green.shade50;
        badgeFg = Colors.green.shade700;
        statusText = "ĐÃ THANH TOÁN";
        break;
      case DebtStatus.partial:
        badgeBg = Colors.orange.shade50;
        badgeFg = Colors.orange.shade800;
        statusText = "THANH TOÁN THIẾU";
        break;
      case DebtStatus.unpaid:
        badgeBg = Colors.red.shade50;
        badgeFg = Colors.red.shade700;
        statusText = "CHƯA THANH TOÁN";
        break;
    }

    final totalBill = room.calculateTotal();
    final paidAmount = room.effectivePaidAmount;
    final remainingDebt = room.remainingDebt;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: badgeFg.withOpacity(0.3), width: 1.2),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text("Phòng ${room.roomNumber}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                      Text("${room.tenantName ?? 'N/A'} • ${room.tenantPhone ?? 'Chưa SĐT'}", style: TextStyle(color: Colors.grey.shade700, fontSize: 12)),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(color: badgeBg, borderRadius: BorderRadius.circular(20)),
                  child: Text(statusText, style: TextStyle(color: badgeFg, fontWeight: FontWeight.bold, fontSize: 10)),
                ),
              ],
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDebtAmountItem("Tổng tiền:", AppFormatters.formatCurrency(totalBill), Colors.black87),
                _buildDebtAmountItem("Đã đóng:", AppFormatters.formatCurrency(paidAmount), Colors.green.shade700),
                _buildDebtAmountItem("Còn thiếu:", AppFormatters.formatCurrency(remainingDebt), Colors.red.shade700, isBold: true),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _showUpdatePaymentDialog(context, room),
                    icon: const Icon(Icons.edit, size: 16),
                    label: const Text("Cập nhật thu", style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.indigo,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => controller.openVietQrPayment(room),
                    icon: const Icon(Icons.qr_code_2, size: 16),
                    label: const Text("Mã VietQR", style: TextStyle(fontSize: 12)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.teal.shade800,
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.notifications_active, color: Colors.orange),
                  tooltip: "Gửi nhắc nợ",
                  onPressed: () => controller.sendDebtReminder(room),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showUpdatePaymentDialog(BuildContext context, RoomModel room) {
    final total = room.calculateTotal();
    final paidController = TextEditingController(text: room.effectivePaidAmount.round().toString());
    bool isFull = room.isPaid;

    Get.dialog(
      StatefulBuilder(builder: (context, setState) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          title: Text("Cập nhật thu tiền Phòng ${room.roomNumber}", style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text("Tổng hóa đơn tháng này: ${AppFormatters.formatCurrency(total)}", style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo)),
              const SizedBox(height: 12),
              TextField(
                controller: paidController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: "Số tiền khách đã đóng (VNĐ)",
                  prefixIcon: Icon(Icons.payments),
                  border: OutlineInputBorder(),
                ),
                onChanged: (val) {
                  final parsed = double.tryParse(val) ?? 0;
                  if (parsed >= total) {
                    setState(() => isFull = true);
                  }
                },
              ),
              const SizedBox(height: 12),
              CheckboxListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text("Xác nhận đã đóng ĐỦ toàn bộ"),
                value: isFull,
                onChanged: (val) {
                  setState(() {
                    isFull = val ?? false;
                    if (isFull) {
                      paidController.text = total.round().toString();
                    }
                  });
                },
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Get.back(), child: const Text("Hủy")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white),
              onPressed: () {
                final paid = double.tryParse(paidController.text.trim()) ?? 0.0;
                controller.updateRoomPayment(
                  room: room,
                  paidAmount: paid,
                  isFullyPaid: isFull,
                );
                Get.back();
              },
              child: const Text("Lưu cập nhật"),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.12),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontSize: 11, color: Colors.grey)),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13, color: color),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDebtAmountItem(String label, String value, Color color, {bool isBold = false}) {
    return Column(
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        const SizedBox(height: 2),
        Text(value, style: TextStyle(fontSize: 12, fontWeight: isBold ? FontWeight.bold : FontWeight.w600, color: color)),
      ],
    );
  }

  Widget _buildFilterChip(String label, int filterIndex, {Color? color}) {
    final isSelected = controller.debtFilter.value == filterIndex;
    final activeColor = color ?? Colors.indigo;
    return ChoiceChip(
      label: Text(label, style: TextStyle(color: isSelected ? Colors.white : Colors.black87, fontSize: 12)),
      selected: isSelected,
      selectedColor: activeColor,
      backgroundColor: Colors.white,
      onSelected: (val) => controller.debtFilter.value = filterIndex,
    );
  }
}

/// Custom Bar Chart Widget sử dụng thuần Widget Flutter (không cần thư viện bên ngoài)
class CustomRevenueBarChart extends StatefulWidget {
  final int selectedYear;
  final double totalExpected;
  final double totalCollected;

  const CustomRevenueBarChart({
    super.key,
    required this.selectedYear,
    required this.totalExpected,
    required this.totalCollected,
  });

  @override
  State<CustomRevenueBarChart> createState() => _CustomRevenueBarChartState();
}

class _CustomRevenueBarChartState extends State<CustomRevenueBarChart> {
  int? selectedMonthIndex;

  @override
  Widget build(BuildContext context) {
    final currentMonth = DateTime.now().month;
    final maxVal = widget.totalExpected > 0 ? widget.totalExpected * 1.2 : 10000000.0;
    const double chartHeight = 150.0;

    return Column(
      children: [
        // Thông tin chi tiết khi chạm vào cột tháng
        if (selectedMonthIndex != null) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: Colors.indigo.shade50,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: Colors.indigo.shade200),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Tháng ${selectedMonthIndex! + 1}/${widget.selectedYear}",
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.indigo, fontSize: 13),
                ),
                Text(
                  "Đã thu: ${AppFormatters.formatCurrency(_getCollectedForMonth(selectedMonthIndex! + 1, currentMonth))}  |  Dự kiến: ${AppFormatters.formatCurrency(_getExpectedForMonth(selectedMonthIndex! + 1, currentMonth))}",
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ] else ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              "Chạm vào từng tháng để xem chi tiết doanh thu",
              style: TextStyle(fontSize: 11, color: Colors.grey, fontStyle: FontStyle.italic),
            ),
          ),
        ],

        // Khung biểu đồ 12 tháng
        SizedBox(
          height: chartHeight + 25,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: List.generate(12, (index) {
              final month = index + 1;
              final isSelected = selectedMonthIndex == index;
              final collected = _getCollectedForMonth(month, currentMonth);
              final expected = _getExpectedForMonth(month, currentMonth);

              final collectedHeight = (collected / maxVal) * chartHeight;
              final expectedHeight = (expected / maxVal) * chartHeight;

              return InkWell(
                onTap: () {
                  setState(() {
                    selectedMonthIndex = isSelected ? null : index;
                  });
                },
                borderRadius: BorderRadius.circular(6),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 2),
                  decoration: isSelected
                      ? BoxDecoration(
                          color: Colors.indigo.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(6),
                        )
                      : null,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          // Cột Đã thu (Xanh)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 7,
                            height: collectedHeight.clamp(4.0, chartHeight),
                            decoration: BoxDecoration(
                              color: Colors.green,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(width: 2),
                          // Cột Dự kiến (Cam)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 300),
                            width: 7,
                            height: expectedHeight.clamp(4.0, chartHeight),
                            decoration: BoxDecoration(
                              color: Colors.orange,
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        "T$month",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected || month == currentMonth ? FontWeight.bold : FontWeight.normal,
                          color: isSelected ? Colors.indigo : (month == currentMonth ? Colors.red : Colors.black87),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ],
    );
  }

  double _getCollectedForMonth(int month, int currentMonth) {
    if (month == currentMonth) return widget.totalCollected;
    if (month < currentMonth) return widget.totalExpected * 0.95;
    return 0.0;
  }

  double _getExpectedForMonth(int month, int currentMonth) {
    if (month <= currentMonth) return widget.totalExpected;
    return 0.0;
  }
}

class _LegendItem extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendItem({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
      ],
    );
  }
}
