import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import 'package:share_plus/share_plus.dart';
import '../../../data/models/room_model.dart';
import '../../../../core/utils/contract_helper.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../routes/app_routes.dart';

class RoomDetailView extends StatefulWidget {
  final RoomModel? room;
  const RoomDetailView({super.key, this.room});

  @override
  State<RoomDetailView> createState() => _RoomDetailViewState();
}

class _RoomDetailViewState extends State<RoomDetailView> {
  late RoomModel room;
  final RoomRepository _repository = RoomRepository();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  late TextEditingController tenantController;
  late TextEditingController phoneController;
  late TextEditingController oldElecController;
  late TextEditingController newElecController;
  late TextEditingController oldWaterController;
  late TextEditingController newWaterController;

  File? elecPhotoFile;
  File? waterPhotoFile;
  bool isUploading = false;

  @override
  void initState() {
    super.initState();
    room = widget.room ?? Get.arguments as RoomModel;
    tenantController = TextEditingController(text: room.tenantName ?? '');
    phoneController = TextEditingController(text: room.tenantPhone ?? '');
    oldElecController = TextEditingController(text: room.oldElectricity.toString());
    newElecController = TextEditingController(text: room.newElectricity.toString());
    oldWaterController = TextEditingController(text: room.oldWater.toString());
    newWaterController = TextEditingController(text: room.newWater.toString());
  }

  /// Chụp ảnh đồng hồ điện bằng Camera
  Future<void> _captureElecPhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (photo != null) {
        setState(() {
          elecPhotoFile = File(photo.path);
        });
      }
    } catch (e) {
      Get.snackbar('Lỗi máy ảnh', 'Không thể mở máy ảnh: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  /// Chụp ảnh đồng hồ nước bằng Camera
  Future<void> _captureWaterPhoto() async {
    try {
      final XFile? photo = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (photo != null) {
        setState(() {
          waterPhotoFile = File(photo.path);
        });
      }
    } catch (e) {
      Get.snackbar('Lỗi máy ảnh', 'Không thể mở máy ảnh: $e',
          backgroundColor: Colors.red, colorText: Colors.white);
    }
  }

  Future<void> _saveChanges() async {
    setState(() {
      isUploading = true;
      room.tenantName = tenantController.text.isEmpty ? null : tenantController.text;
      room.tenantPhone = phoneController.text.isEmpty ? null : phoneController.text;
      room.oldElectricity = int.tryParse(oldElecController.text) ?? 0;
      room.newElectricity = int.tryParse(newElecController.text) ?? 0;
      room.oldWater = int.tryParse(oldWaterController.text) ?? 0;
      room.newWater = int.tryParse(newWaterController.text) ?? 0;

      if (room.tenantName != null) {
        room.status = RoomStatus.rented;
      }
    });

    try {
      // Upload ảnh minh chứng đồng hồ điện nếu có chụp mới
      if (elecPhotoFile != null) {
        final ref = _storage.ref().child('meter_proofs/${room.id}/electricity_${DateTime.now().millisecondsSinceEpoch}.jpg');
        if (kIsWeb) {
          final bytes = await elecPhotoFile!.readAsBytes();
          await ref.putData(bytes);
        } else {
          await ref.putFile(elecPhotoFile!);
        }
        room.electricityMeterPhotoUrl = await ref.getDownloadURL();
      }

      // Upload ảnh minh chứng đồng hồ nước nếu có chụp mới
      if (waterPhotoFile != null) {
        final ref = _storage.ref().child('meter_proofs/${room.id}/water_${DateTime.now().millisecondsSinceEpoch}.jpg');
        if (kIsWeb) {
          final bytes = await waterPhotoFile!.readAsBytes();
          await ref.putData(bytes);
        } else {
          await ref.putFile(waterPhotoFile!);
        }
        room.waterMeterPhotoUrl = await ref.getDownloadURL();
      }

      await _repository.updateRoomStatusAndContract(room);
      Get.snackbar('Thành công', 'Cập nhật thông tin phòng và ảnh minh chứng thành công!', 
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green,
          colorText: Colors.white);
    } catch (e) {
      Get.snackbar('Lỗi', 'Không thể lưu dữ liệu: $e', 
          backgroundColor: Colors.red,
          colorText: Colors.white);
    } finally {
      setState(() {
        isUploading = false;
      });
    }
  }

  Future<void> _endContract() async {
    final bool? confirm = await Get.dialog<bool>(
      AlertDialog(
        title: const Text('Xác nhận kết thúc'),
        content: Text('Bạn có chắc chắn muốn kết thúc hợp đồng phòng ${room.roomNumber}? Dữ liệu khách thuê sẽ bị xóa.'),
        actions: [
          TextButton(onPressed: () => Get.back(result: false), child: const Text('Hủy')),
          TextButton(
            onPressed: () => Get.back(result: true), 
            child: const Text('Kết thúc', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm == true) {
      setState(() {
        room.status = RoomStatus.available;
        room.tenantName = null;
        room.tenantPhone = null;
        room.tenantIdCard = null;
        room.contractStartDate = null;
        room.contractEndDate = null;
        room.depositAmount = null;
        room.contractTerms = null;
        
        // Cập nhật lại các controller
        tenantController.text = '';
        phoneController.text = '';
      });

      try {
        await _repository.updateRoomStatusAndContract(room);
        Get.back(); // Quay lại trang chủ
        Get.snackbar('Thành công', 'Hợp đồng đã kết thúc. Phòng hiện đang trống.',
            snackPosition: SnackPosition.BOTTOM,
            backgroundColor: Colors.orange,
            colorText: Colors.white);
      } catch (e) {
        Get.snackbar('Lỗi', 'Không thể cập nhật trạng thái: $e', backgroundColor: Colors.red);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Chi Tiết ${room.roomNumber}', style: const TextStyle(color: Colors.white)),
        backgroundColor: Colors.indigo,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Thông Tin Khách Thuê', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo)),
            TextField(controller: tenantController, decoration: const InputDecoration(labelText: 'Họ và tên khách')),
            TextField(controller: phoneController, keyboardType: TextInputType.phone, decoration: const InputDecoration(labelText: 'Số điện thoại')),
            const SizedBox(height: 20),
            
            const Text('Chỉ Số Điện / Nước', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.indigo)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(child: TextField(controller: oldElecController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Điện cũ (kWh)'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: newElecController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Điện mới (kWh)'))),
              ],
            ),
            Row(
              children: [
                Expanded(child: TextField(controller: oldWaterController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nước cũ (m³)'))),
                const SizedBox(width: 12),
                Expanded(child: TextField(controller: newWaterController, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Nước mới (m³)'))),
              ],
            ),
            const SizedBox(height: 16),

            // --- KHU VỰC CHỤP ẢNH MINH CHỨNG ĐỒNG HỒ ---
            const Text('Ảnh Minh Chứng Đồng Hồ (Chụp từ Camera)', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.indigo)),
            const SizedBox(height: 8),
            Row(
              children: [
                // Ảnh đồng hồ điện
                Expanded(
                  child: _buildMeterPhotoCard(
                    title: 'Đồng hồ điện',
                    localFile: elecPhotoFile,
                    networkUrl: room.electricityMeterPhotoUrl,
                    onCapture: _captureElecPhoto,
                  ),
                ),
                const SizedBox(width: 12),
                // Ảnh đồng hồ nước
                Expanded(
                  child: _buildMeterPhotoCard(
                    title: 'Đồng hồ nước',
                    localFile: waterPhotoFile,
                    networkUrl: room.waterMeterPhotoUrl,
                    onCapture: _captureWaterPhoto,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: isUploading ? null : _saveChanges,
                    icon: isUploading
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                        : const Icon(Icons.save),
                    label: Text(isUploading ? 'Đang lưu...' : 'Lưu Thay Đổi'),
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.indigo, foregroundColor: Colors.white, padding: const EdgeInsets.symmetric(vertical: 12)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => Get.toNamed(Routes.BILL_DETAIL, arguments: room),
                    icon: const Icon(Icons.receipt_long),
                    label: const Text('Chi tiết báo phí'),
                    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                  ),
                ),
              ],
            ),
            if (room.status == RoomStatus.rented) ...[
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final file = await ContractHelper.generateWordContract(room);
                        await Share.shareXFiles([XFile(file.path)], text: 'Hợp đồng thuê phòng ${room.roomNumber}');
                      },
                      icon: const Icon(Icons.description),
                      label: const Text('Hợp đồng (Word)'),
                      style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 12)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: _endContract,
                  icon: const Icon(Icons.no_accounts, color: Colors.red),
                  label: const Text('Kết thúc hợp đồng', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMeterPhotoCard({
    required String title,
    File? localFile,
    String? networkUrl,
    required VoidCallback onCapture,
  }) {
    Widget imageWidget;

    if (localFile != null) {
      imageWidget = kIsWeb
          ? Image.network(localFile.path, height: 110, width: double.infinity, fit: BoxFit.cover)
          : Image.file(localFile, height: 110, width: double.infinity, fit: BoxFit.cover);
    } else if (networkUrl != null && networkUrl.isNotEmpty) {
      imageWidget = Image.network(
        networkUrl,
        height: 110,
        width: double.infinity,
        fit: BoxFit.cover,
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const SizedBox(height: 110, child: Center(child: CircularProgressIndicator()));
        },
        errorBuilder: (context, error, stackTrace) => Container(
          height: 110,
          color: Colors.grey.shade200,
          child: const Icon(Icons.broken_image, color: Colors.grey),
        ),
      );
    } else {
      imageWidget = Container(
        height: 110,
        color: Colors.grey.shade100,
        child: const Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.camera_alt_outlined, color: Colors.grey, size: 30),
            SizedBox(height: 4),
            Text('Chưa có ảnh', style: TextStyle(fontSize: 11, color: Colors.grey)),
          ],
        ),
      );
    }

    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: BorderSide(color: Colors.grey.shade300)),
      child: Column(
        children: [
          Stack(
            children: [
              imageWidget,
              Positioned(
                top: 4,
                left: 4,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(color: Colors.black.withOpacity(0.6), borderRadius: BorderRadius.circular(4)),
                  child: Text(title, style: const TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: onCapture,
              icon: const Icon(Icons.camera_alt, size: 14),
              label: const Text('Chụp Camera', style: TextStyle(fontSize: 11)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.indigo,
                foregroundColor: Colors.white,
                shape: const RoundedRectangleBorder(),
                padding: const EdgeInsets.symmetric(vertical: 8),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
