import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/register_controller.dart';
import '../../../routes/app_routes.dart';

class RegisterView extends GetView<RegisterController> {
  const RegisterView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: const Text("Đăng ký tài khoản Chủ trọ", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // --- NHÓM 1: THÔNG TIN TÀI KHOẢN ---
            _buildSectionHeader(Icons.lock_outline, "Thông tin tài khoản đăng nhập"),
            const SizedBox(height: 10),
            _buildCard([
              _buildTextField(
                controller: controller.usernameController,
                label: "Tên đăng nhập / Email *",
                hintText: "VD: chutro123 hoặc chutro@gmail.com",
                icon: Icons.account_circle_outlined,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.passwordController,
                label: "Mật khẩu (ít nhất 6 ký tự) *",
                icon: Icons.lock_outline,
                obscureText: true,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.confirmPasswordController,
                label: "Xác nhận mật khẩu *",
                icon: Icons.lock_reset_outlined,
                obscureText: true,
              ),
            ]),
            const SizedBox(height: 20),

            // --- NHÓM 2: THÔNG TIN NHÀ TRỌ ---
            _buildSectionHeader(Icons.home_work_outlined, "Thông tin chủ trọ & Nhà trọ"),
            const SizedBox(height: 10),
            _buildCard([
              _buildTextField(
                controller: controller.fullNameController,
                label: "Họ và tên chủ trọ *",
                icon: Icons.person_outline,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.phoneController,
                label: "Số điện thoại liên hệ *",
                icon: Icons.phone_outlined,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.houseNameController,
                label: "Tên nhà trọ / Khu trọ *",
                icon: Icons.domain,
                hintText: "VD: Nhà trọ An Bình",
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.addressController,
                label: "Địa chỉ chi tiết nhà trọ *",
                icon: Icons.location_on_outlined,
                hintText: "VD: 123 Lê Hồng Phong, P.5, TP.HCM",
                maxLines: 2,
              ),
            ]),
            const SizedBox(height: 20),

            // --- NHÓM 3: THÔNG TIN NGÂN HÀNG NHẬN TIỀN (VIETQR) ---
            _buildSectionHeader(Icons.account_balance_outlined, "Tài khoản nhận tiền chuyển khoản (VietQR)"),
            const SizedBox(height: 10),
            _buildCard([
              const Text("Chọn Ngân hàng nhận tiền *", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
              const SizedBox(height: 8),
              Obx(() => Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: controller.selectedBankId.value,
                        items: controller.popularBanks.entries.map((entry) {
                          return DropdownMenuItem<String>(
                            value: entry.key,
                            child: Text(entry.value, style: const TextStyle(fontSize: 13)),
                          );
                        }).toList(),
                        onChanged: (val) {
                          if (val != null) controller.selectedBankId.value = val;
                        },
                      ),
                    ),
                  )),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.accountNoController,
                label: "Số tài khoản ngân hàng *",
                icon: Icons.credit_card_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              _buildTextField(
                controller: controller.accountNameController,
                label: "Tên chủ tài khoản (In hoa không dấu) *",
                icon: Icons.badge_outlined,
                hintText: "VD: NGUYEN VAN A",
              ),
            ]),
            const SizedBox(height: 28),

            // NÚT ĐĂNG KÝ
            Obx(() => ElevatedButton(
                  onPressed: controller.isLoading.value ? null : controller.register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: controller.isLoading.value
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text("ĐĂNG KÝ TÀI KHOẢN CHỦ TRỌ",
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold)),
                )),

            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text("Đã có tài khoản? ", style: TextStyle(color: Colors.grey)),
                GestureDetector(
                  onTap: () => Get.offNamed(Paths.LOGIN),
                  child: const Text("Đăng nhập ngay",
                      style: TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                ),
              ],
            ),
            const SizedBox(height: 24),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    return Row(
      children: [
        Icon(icon, color: Colors.indigo, size: 20),
        const SizedBox(width: 8),
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15, color: Colors.indigo),
        ),
      ],
    );
  }

  Widget _buildCard(List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    String? hintText,
    bool obscureText = false,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon, color: Colors.indigo.shade400, size: 20),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      ),
    );
  }
}
