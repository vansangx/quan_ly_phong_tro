import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/create_contract_controller.dart';

class CreateContractView extends GetView<CreateContractController> {
  const CreateContractView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF2F4F7),
      appBar: AppBar(
        title: const Text(
          'Tạo hợp đồng',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
        elevation: 0,
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                _buildCustomerInfoCard(),
                const SizedBox(height: 16),
                _buildRoomInfoCard(),
                const SizedBox(height: 16),
                _buildDurationCard(),
                const SizedBox(height: 16),
                _buildServiceCard(),
                const SizedBox(height: 16),
                _buildNotesCard(),
                const SizedBox(height: 80), // Space for bottom button
              ],
            ),
          ),
          Obx(() => controller.isUploading.value
              ? Container(
                  color: Colors.black.withOpacity(0.3),
                  child: const Center(
                    child: Card(
                      child: Padding(
                        padding: EdgeInsets.all(24.0),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text("Đang tải ảnh và lưu hợp đồng..."),
                          ],
                        ),
                      ),
                    ),
                  ),
                )
              : const SizedBox.shrink()),
        ],
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16.0),
        color: Colors.white,
        child: Obx(() => ElevatedButton(
          onPressed: controller.isUploading.value ? null : controller.saveContract,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          child: const Text('Lưu hợp đồng', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        )),
      ),
    );
  }

  Widget _buildCard({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  InputDecoration _buildInputDecoration(String label, {bool isRequired = false}) {
    return InputDecoration(
      labelText: isRequired ? '$label *' : label,
      labelStyle: TextStyle(color: isRequired ? Colors.black87 : Colors.grey.shade600),
      floatingLabelStyle: TextStyle(color: isRequired ? Colors.red.shade700 : Colors.indigo),
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: Colors.grey.shade300),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.indigo, width: 2),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
    );
  }

  Widget _buildCustomerInfoCard() {
    return _buildCard(
      children: [
        TextField(
          controller: controller.contractNoController,
          decoration: _buildInputDecoration('Số hợp đồng', isRequired: true),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.customerNameController,
                decoration: _buildInputDecoration('Tên khách hàng', isRequired: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller.phoneController,
                decoration: _buildInputDecoration('Điện thoại', isRequired: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller.addressController,
          decoration: _buildInputDecoration('Địa chỉ', isRequired: true),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: controller.idCardController,
          decoration: _buildInputDecoration('Số CCCD', isRequired: true),
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => controller.pickImage(true),
                child: Obx(() => _buildIdCardFrame('Mặt trước CCCD', controller.idCardFront.value)),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: InkWell(
                onTap: () => controller.pickImage(false),
                child: Obx(() => _buildIdCardFrame('Mặt sau CCCD', controller.idCardBack.value)),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIdCardFrame(String label, dynamic imageFile) {
    return Container(
      height: 100,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Stack(
        children: [
          Center(
            child: imageFile != null
                ? (kIsWeb
                    ? Image.network(imageFile.path, fit: BoxFit.cover, width: double.infinity, height: double.infinity)
                    : Image.file(imageFile, fit: BoxFit.cover, width: double.infinity, height: double.infinity))
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.contact_mail_outlined, color: Colors.grey.shade400, size: 32),
                      const SizedBox(height: 4),
                      Text(label, style: TextStyle(color: Colors.grey.shade500, fontSize: 10)),
                    ],
                  ),
          ),
          Positioned(
            top: 4,
            right: 4,
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: const BoxDecoration(color: Colors.white70, shape: BoxShape.circle),
              child: Icon(Icons.edit, color: Colors.indigo.shade400, size: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRoomInfoCard() {
    return _buildCard(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.roomNumberController,
                readOnly: true,
                decoration: _buildInputDecoration('Phòng', isRequired: true).copyWith(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller.occupantsController,
                keyboardType: TextInputType.number,
                decoration: _buildInputDecoration('Số người ở', isRequired: true),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.rentPriceController,
                readOnly: true,
                decoration: _buildInputDecoration('Tiền phòng', isRequired: true),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller.depositController,
                decoration: _buildInputDecoration('Tiền cọc'),
              ),
            ),
          ],
        ),
        Obx(() => CheckboxListTile(
          value: controller.showDepositOnInvoice.value,
          onChanged: (val) => controller.showDepositOnInvoice.value = val!,
          title: const Text('Hiển thị tiền cọc trên hóa đơn', style: TextStyle(fontSize: 13)),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
        )),
      ],
    );
  }

  Widget _buildDurationCard() {
    return _buildCard(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: controller.signingDateController,
                readOnly: true,
                decoration: _buildInputDecoration('Ngày ký HĐ', isRequired: true).copyWith(
                  suffixIcon: const Icon(Icons.calendar_today, size: 20),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: controller.durationMonthsController,
                keyboardType: TextInputType.number,
                decoration: _buildInputDecoration('Số tháng HĐ', isRequired: true),
              ),
            ),
          ],
        ),
        Obx(() => CheckboxListTile(
          value: controller.remindBeforeExpiry.value,
          onChanged: (val) => controller.remindBeforeExpiry.value = val!,
          title: const Text('Nhắc tôi trước 1 tháng khi hợp đồng này hết hạn', style: TextStyle(fontSize: 13)),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
        )),
      ],
    );
  }

  Widget _buildServiceCard() {
    return _buildCard(
      children: [
        TextField(
          controller: controller.electricityIndexController,
          keyboardType: TextInputType.number,
          decoration: _buildInputDecoration('Chỉ số điện', isRequired: true),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: Obx(() => CheckboxListTile(
                value: controller.parkingService.value,
                onChanged: (val) => controller.parkingService.value = val!,
                title: const Text('Gửi xe 10.000 đ/chiếc', style: TextStyle(fontSize: 13)),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
              )),
            ),
            Expanded(
              child: TextField(
                controller: controller.vehicleQtyController,
                keyboardType: TextInputType.number,
                decoration: _buildInputDecoration('SL xe', isRequired: true).copyWith(
                  filled: true,
                  fillColor: Colors.grey.shade100,
                ),
              ),
            ),
          ],
        ),
        Obx(() => CheckboxListTile(
          value: controller.internetService.value,
          onChanged: (val) => controller.internetService.value = val!,
          title: const Text('Internet 100.000 đ/phòng', style: TextStyle(fontSize: 13)),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
        )),
        Obx(() => CheckboxListTile(
          value: controller.laundryService.value,
          onChanged: (val) => controller.laundryService.value = val!,
          title: const Text('Giặt sấy 50.000 đ/phòng', style: TextStyle(fontSize: 13)),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
        )),
      ],
    );
  }

  Widget _buildNotesCard() {
    return _buildCard(
      children: [
        TextField(
          controller: controller.notesController,
          maxLines: 4,
          decoration: _buildInputDecoration('Ghi chú (phụ lục bàn giao thiết bị trong p...'),
        ),
        Obx(() => CheckboxListTile(
          value: controller.showNotesOnInvoice.value,
          onChanged: (val) => controller.showNotesOnInvoice.value = val!,
          title: const Text('Hiển thị ghi chú trên hóa đơn', style: TextStyle(fontSize: 13)),
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          dense: true,
        )),
      ],
    );
  }
}
