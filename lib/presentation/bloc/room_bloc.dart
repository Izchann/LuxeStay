import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/room_repository.dart';
import '../../domain/entities/room_entity.dart';
import '../../core/utils/exceptions.dart';

// Events
abstract class RoomEvent extends Equatable {
  const RoomEvent();

  @override
  List<Object?> get props => [];
}

class RoomFetchAllEvent extends RoomEvent {
  const RoomFetchAllEvent();
}

class RoomFetchByIdEvent extends RoomEvent {
  final String roomId;

  const RoomFetchByIdEvent(this.roomId);

  @override
  List<Object?> get props => [roomId];
}

class RoomCreateEvent extends RoomEvent {
  final RoomEntity room;

  const RoomCreateEvent(this.room);

  @override
  List<Object?> get props => [room];
}

class RoomUpdateEvent extends RoomEvent {
  final String roomId;
  final RoomEntity room;

  const RoomUpdateEvent(this.roomId, this.room);

  @override
  List<Object?> get props => [roomId, room];
}

class RoomDeleteEvent extends RoomEvent {
  final String roomId;

  const RoomDeleteEvent(this.roomId);

  @override
  List<Object?> get props => [roomId];
}

class RoomUpdateAvailabilityEvent extends RoomEvent {
  final String roomId;
  final bool isAvailable;

  const RoomUpdateAvailabilityEvent(this.roomId, this.isAvailable);

  @override
  List<Object?> get props => [roomId, isAvailable];
}

// States
abstract class RoomState extends Equatable {
  const RoomState();

  @override
  List<Object?> get props => [];
}

class RoomInitial extends RoomState {
  const RoomInitial();
}

class RoomLoading extends RoomState {
  const RoomLoading();
}

class RoomsLoaded extends RoomState {
  final List<RoomEntity> rooms;

  const RoomsLoaded(this.rooms);

  @override
  List<Object?> get props => [rooms];
}

class RoomLoaded extends RoomState {
  final RoomEntity room;

  const RoomLoaded(this.room);

  @override
  List<Object?> get props => [room];
}

class RoomSuccess extends RoomState {
  final String message;

  const RoomSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class RoomFailure extends RoomState {
  final String message;

  const RoomFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class RoomBloc extends Bloc<RoomEvent, RoomState> {
  final RoomRepository _roomRepository;

  RoomBloc(this._roomRepository) : super(const RoomInitial()) {
    on<RoomFetchAllEvent>(_onFetchAll);
    on<RoomFetchByIdEvent>(_onFetchById);
    on<RoomCreateEvent>(_onCreate);
    on<RoomUpdateEvent>(_onUpdate);
    on<RoomDeleteEvent>(_onDelete);
    on<RoomUpdateAvailabilityEvent>(_onUpdateAvailability);
  }

  Future<void> _onFetchAll(
    RoomFetchAllEvent event,
    Emitter<RoomState> emit,
  ) async {
    emit(const RoomLoading());
    try {
      final rooms = await _roomRepository.getAllRooms();
      emit(RoomsLoaded(rooms));
    } on AppException catch (e) {
      emit(RoomFailure(e.message));
    } catch (e) {
      emit(RoomFailure(e.toString()));
    }
  }

  Future<void> _onFetchById(
    RoomFetchByIdEvent event,
    Emitter<RoomState> emit,
  ) async {
    emit(const RoomLoading());
    try {
      final room = await _roomRepository.getRoomById(event.roomId);
      if (room != null) {
        emit(RoomLoaded(room));
      } else {
        emit(const RoomFailure('Room not found'));
      }
    } on AppException catch (e) {
      emit(RoomFailure(e.message));
    } catch (e) {
      emit(RoomFailure(e.toString()));
    }
  }

  Future<void> _onCreate(
    RoomCreateEvent event,
    Emitter<RoomState> emit,
  ) async {
    emit(const RoomLoading());
    try {
      await _roomRepository.createRoom(event.room);
      emit(const RoomSuccess('Room created successfully'));
      // Fetch all rooms after creation
      final rooms = await _roomRepository.getAllRooms();
      emit(RoomsLoaded(rooms));
    } on AppException catch (e) {
      emit(RoomFailure(e.message));
    } catch (e) {
      emit(RoomFailure(e.toString()));
    }
  }

  Future<void> _onUpdate(
    RoomUpdateEvent event,
    Emitter<RoomState> emit,
  ) async {
    emit(const RoomLoading());
    try {
      await _roomRepository.updateRoom(event.roomId, event.room);
      emit(const RoomSuccess('Room updated successfully'));
      // Fetch updated room
      final room = await _roomRepository.getRoomById(event.roomId);
      if (room != null) {
        emit(RoomLoaded(room));
      }
    } on AppException catch (e) {
      emit(RoomFailure(e.message));
    } catch (e) {
      emit(RoomFailure(e.toString()));
    }
  }

  Future<void> _onDelete(
    RoomDeleteEvent event,
    Emitter<RoomState> emit,
  ) async {
    emit(const RoomLoading());
    try {
      await _roomRepository.deleteRoom(event.roomId);
      emit(const RoomSuccess('Room deleted successfully'));
      // Fetch all rooms after deletion
      final rooms = await _roomRepository.getAllRooms();
      emit(RoomsLoaded(rooms));
    } on AppException catch (e) {
      emit(RoomFailure(e.message));
    } catch (e) {
      emit(RoomFailure(e.toString()));
    }
  }

  Future<void> _onUpdateAvailability(
    RoomUpdateAvailabilityEvent event,
    Emitter<RoomState> emit,
  ) async {
    try {
      await _roomRepository.updateRoomAvailability(event.roomId, event.isAvailable);
      emit(const RoomSuccess('Room availability updated successfully'));
      // Fetch all rooms to refresh the list
      final rooms = await _roomRepository.getAllRooms();
      emit(RoomsLoaded(rooms));
    } on AppException catch (e) {
      emit(RoomFailure(e.message));
    } catch (e) {
      emit(RoomFailure(e.toString()));
    }
  }
}
