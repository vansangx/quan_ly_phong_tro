import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:image_picker/image_picker.dart';
import '../../../data/models/room_model.dart';
import '../../../data/repositories/room_repository.dart';
import '../../../../core/utils/formatters.dart';

class CreateContractController extends GetxController {
  late RoomModel room;
  final RoomRepository _repository = RoomRepository();
  final FirebaseStorage _storage = FirebaseStorage.instance;
  final ImagePicker _picker = ImagePicker();

  final contractNoController = TextEditingController(text: "12202609080315");
  final customerNameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();
  final idCardController = TextEditingController();
  final roomNumberController = TextEditingController();
  final occupantsController = TextEditingController(text: "1");
  final rentPriceController = TextEditingController();
  final depositController = TextEditingController();
  final signingDateController = TextEditingController();
  final durationMonthsController = TextEditingController(text: "6");
  final electricityIndexController = TextEditingController();
  final vehicleQtyController = TextEditingController(text: "1");
  final notesController = TextEditingController();

  final showDepositOnInvoice = true.obs;
  final remindBeforeExpiry = false.obs;
  final parkingService = false.obs;
  final internetService = true.obs;
  final laundryService = false.obs;
  final showNotesOnInvoice = true.obs;

  final idCardFront = Rxn<File>();
  final idCardBack = Rxn<File>();
  final isUploading = false.obs;

  @override
  void onInit() {
    super.onInit();
    room = Get.arguments as RoomModel;
    
    roomNumberController.text = room.roomNumber;
    rentPriceController.text = "${AppFormatters.formatCurrency(room.price)}/tháng";
    depositController.text = AppFormatters.formatCurrency(room.price);
    signingDateController.text = AppFormatters.formatDate(DateTime.now());
  }

  Future<void> pickImage(bool isFront) async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      if (isFront) {
        idCardFront.value = File(image.path);
      } else {
        idCardBack.value = File(image.path);
      }
    }
  }

  Future<String?> _uploadImage(File file, String fileName) async {
    try {
      final ref = _storage.ref().child('contracts/${room.id}/$fileName');
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        await ref.putData(bytes);
      } else {
        await ref.putFile(file);
      }
      return await ref.getDownloadURL();
    } catch (e) {
      print("Upload error: $e");
      return null;
    }
  }

  Future<void> saveContract() async {
    if (customerNameController.text.isEmpty || phoneController.text.isEmpty) {
      Get.snackbar(
        "Lỗi",
        "Vui lòng nhập đầy đủ Tên khách hàng và Số điện thoại",
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.redAccent,
        colorText: Colors.white,
      );
      return;
    }

    isUploading.value = true;

    // Upload images if selected
    if (idCardFront.value != null) {
      room.idCardFrontUrl = await _uploadImage(idCardFront.value!, 'id_front.jpg');
    }
    if (idCardBack.value != null) {
      room.idCardBackUrl = await _uploadImage(idCardBack.value!, 'id_back.jpg');
    }

    // 1. Cập nhật thông tin khách hàng và hợp đồng vào đối tượng room
    room.tenantName = customerNameController.text;
    room.tenantPhone = phoneController.text;
    room.tenantIdCard = idCardController.text;
    room.contractTerms = notesController.text;

    // Xử lý tiền cọc (loại bỏ ký tự định dạng tiền tệ)
    String depositText = depositController.text.replaceAll(RegExp(r'[^0-9]'), '');
    room.depositAmount = double.tryParse(depositText);

    // Xử lý ngày tháng
    room.contractStartDate = DateTime.now();
    int months = int.tryParse(durationMonthsController.text) ?? 6;
    room.contractEndDate = DateTime.now().add(Duration(days: months * 30));

    // 2. Chuyển trạng thái sang Đã thuê
    room.status = RoomStatus.rented;

    // 3. Cập nhật lên Firestore qua Repository
    try {
      await _repository.updateRoomStatusAndContract(room);
    } catch (e) {
      Get.snackbar("Lỗi", "Không thể cập nhật dữ liệu lên hệ thống: $e");
      isUploading.value = false;
      return;
    }

    isUploading.value = false;
    // 4. Quay lại màn hình trước và thông báo thành công
    Get.back();
    Get.snackbar(
      "Thành công",
      "Tạo hợp đồng thành công, phòng ${room.roomNumber} đã chuyển sang trạng thái Đã thuê",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.indigo,
      colorText: Colors.white,
      icon: const Icon(Icons.check_circle, color: Colors.white),
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void onClose() {
    contractNoController.dispose();
    customerNameController.dispose();
    phoneController.dispose();
    addressController.dispose();
    idCardController.dispose();
    roomNumberController.dispose();
    occupantsController.dispose();
    rentPriceController.dispose();
    depositController.dispose();
    signingDateController.dispose();
    durationMonthsController.dispose();
    electricityIndexController.dispose();
    vehicleQtyController.dispose();
    notesController.dispose();
    super.onClose();
  }
}
