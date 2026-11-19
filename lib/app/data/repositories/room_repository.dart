import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/room_model.dart';

class RoomRepository {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'rooms';

  // Lấy danh sách phòng theo adminId thời gian thực
  Stream<List<RoomModel>> getRoomsStream(String adminId) {
    return _firestore
        .collection(_collection)
        .where('adminId', isEqualTo: adminId)
        .snapshots()
        .map((snapshot) {
      print("Firestore received \${snapshot.docs.length} documents for admin: \$adminId");
      return snapshot.docs.map((doc) {
        return RoomModel.fromMap(doc.data(), doc.id);
      }).toList();
    });
  }

  // Cập nhật trạng thái phòng và thông tin hợp đồng
  Future<void> updateRoomStatusAndContract(RoomModel updatedRoom) async {
    try {
      await _firestore
          .collection(_collection)
          .doc(updatedRoom.id)
          .update(updatedRoom.toMap());
    } catch (e) {
      print("Update error: \$e");
      rethrow;
    }
  }

  // Thêm phòng mới
  Future<void> addRoom(RoomModel room) async {
    try {
      await _firestore.collection(_collection).doc(room.id).set(room.toMap());
    } catch (e) {
      print("Add room error: \$e");
      rethrow;
    }
  }

  // Đăng nhập dành cho người thuê
  Future<RoomModel?> loginWithRoom(String roomName, String phoneNumber) async {
    try {
      final clean = roomName.trim();
      var query = await _firestore
          .collection(_collection)
          .where('roomNumber', isEqualTo: clean)
          .where('tenantPhone', isEqualTo: phoneNumber)
          .limit(1)
          .get();

      if (query.docs.isEmpty) {
        // Thử tìm theo định dạng "P.xxx" nếu người dùng chỉ nhập số phòng
        String formatted = clean;
        if (!clean.toLowerCase().startsWith('p.')) {
          if (clean.toLowerCase().startsWith('p')) {
            formatted = 'P.${clean.substring(1).trim()}';
          } else {
            formatted = 'P.$clean';
          }
        }
        query = await _firestore
            .collection(_collection)
            .where('roomNumber', isEqualTo: formatted)
            .where('tenantPhone', isEqualTo: phoneNumber)
            .limit(1)
            .get();
      }

      if (query.docs.isNotEmpty) {
        final doc = query.docs.first;
        return RoomModel.fromMap(doc.data(), doc.id);
      }
      return null;
    } catch (e) {
      print("Login error: $e");
      return null;
    }
  }
}
