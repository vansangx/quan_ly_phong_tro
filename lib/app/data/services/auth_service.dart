import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/room_model.dart';

enum UserRole { admin, tenant }

class AuthService extends GetxService {
  final _storage = GetStorage();
  final _firestore = FirebaseFirestore.instance;
  final _fcm = FirebaseMessaging.instance;
  
  final isLoggedIn = false.obs;
  final userRole = UserRole.tenant.obs;
  final currentRoom = Rxn<RoomModel>();
  final adminId = ''.obs;

  Future<AuthService> init() async {
    isLoggedIn.value = _storage.read('isLoggedIn') ?? false;
    String? role = _storage.read('role');
    userRole.value = role == 'admin' ? UserRole.admin : UserRole.tenant;
    adminId.value = _storage.read('adminId') ?? '';
    
    await _fcm.requestPermission();

    String? roomId = _storage.read('roomId');
    if (isLoggedIn.value && userRole.value == UserRole.tenant && roomId != null) {
      await _reloadRoomData(roomId);
      await _updateFcmToken(roomId);
    }
    return this;
  }

  Future<void> _updateFcmToken(String roomId) async {
    try {
      String? token = await _fcm.getToken();
      if (token != null) {
        await _firestore.collection('rooms').doc(roomId).update({'fcmToken': token});
      }
    } catch (e) {
      print("Error updating FCM token: \$e");
    }
  }

  Future<void> _reloadRoomData(String roomId) async {
    try {
      final doc = await _firestore.collection('rooms').doc(roomId).get();
      if (doc.exists) {
        currentRoom.value = RoomModel.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      print("Error reloading room data: \$e");
    }
  }

  void loginAsTenant(RoomModel room) async {
    isLoggedIn.value = true;
    userRole.value = UserRole.tenant;
    currentRoom.value = room;
    _storage.write('isLoggedIn', true);
    _storage.write('role', 'tenant');
    _storage.write('roomId', room.id);
    await _updateFcmToken(room.id);
  }

  void loginAsAdmin(String id) {
    isLoggedIn.value = true;
    userRole.value = UserRole.admin;
    adminId.value = id;
    _storage.write('isLoggedIn', true);
    _storage.write('role', 'admin');
    _storage.write('adminId', id);
  }

  void logout() {
    isLoggedIn.value = false;
    userRole.value = UserRole.tenant;
    currentRoom.value = null;
    adminId.value = '';
    _storage.erase();
    Get.offAllNamed('/login');
  }
}
