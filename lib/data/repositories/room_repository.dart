import '../../domain/entities/room_entity.dart';
import '../datasources/services/firebase_service.dart';
import '../models/room_model.dart';

abstract class RoomRepository {
  Future<List<RoomEntity>> getAllRooms();
  Future<RoomEntity?> getRoomById(String id);
  Future<RoomEntity> createRoom(RoomEntity room);
  Future<void> updateRoom(String id, RoomEntity room);
  Future<void> deleteRoom(String id);
  Future<void> updateRoomAvailability(String id, bool isAvailable);
}

class RoomRepositoryImpl implements RoomRepository {
  final FirebaseService _firebaseService;

  RoomRepositoryImpl(this._firebaseService);

  @override
  Future<List<RoomEntity>> getAllRooms() async {
    final models = await _firebaseService.getAllRooms();
    return models.map((model) => model.toEntity()).toList();
  }

  @override
  Future<RoomEntity?> getRoomById(String id) async {
    final model = await _firebaseService.getRoomById(id);
    return model?.toEntity();
  }

  @override
  Future<RoomEntity> createRoom(RoomEntity room) async {
    final roomModel = RoomModel.fromEntity(room);
    final created = await _firebaseService.createRoom(roomModel);
    return created.toEntity();
  }

  @override
  Future<void> updateRoom(String id, RoomEntity room) async {
    final roomModel = RoomModel.fromEntity(room);
    final data = roomModel.toJson();
    data.remove('id'); // Don't update the ID
    await _firebaseService.updateRoom(id, data);
  }

  @override
  Future<void> deleteRoom(String id) async {
    await _firebaseService.deleteRoom(id);
  }

  @override
  Future<void> updateRoomAvailability(String id, bool isAvailable) async {
    await _firebaseService.updateRoom(id, {'isAvailable': isAvailable});
  }
}
