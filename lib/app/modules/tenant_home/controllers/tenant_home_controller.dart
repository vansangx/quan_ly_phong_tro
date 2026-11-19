import 'package:get/get.dart';
import '../../../data/models/room_model.dart';
import '../../../data/services/auth_service.dart';
import '../../home/controllers/home_controller.dart';

class TenantHomeController extends GetxController {
  final authService = Get.find<AuthService>();
  final room = Rxn<RoomModel>();

  @override
  void onInit() {
    super.onInit();
    _loadTenantRoom();
  }

  void _loadTenantRoom() {
    if (authService.currentRoom.value != null) {
      room.value = authService.currentRoom.value;
    } else {
      // Fallback nếu app bị restart
      room.value = _createMockRoom();
    }
  }

  RoomModel _createMockRoom() {
    return RoomModel(
      id: 'mock-1',
      roomNumber: 'P.102',
      price: 3500000,
      status: RoomStatus.rented,
      tenantName: 'Người thuê',
      tenantPhone: '0901234567',
      oldElectricity: 100,
      newElectricity: 150,
      contractStartDate: DateTime.now().subtract(const Duration(days: 30)),
      contractEndDate: DateTime.now().add(const Duration(days: 150)),
      depositAmount: 3500000,
    );
  }

  void logout() {
    authService.logout();
  }
}
