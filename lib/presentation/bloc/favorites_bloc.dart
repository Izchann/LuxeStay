import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/user_repository.dart';

// Events
abstract class FavoritesEvent extends Equatable {
  const FavoritesEvent();

  @override
  List<Object?> get props => [];
}

class FavoritesLoadEvent extends FavoritesEvent {
  final String userId;

  const FavoritesLoadEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class FavoritesToggleEvent extends FavoritesEvent {
  final String userId;
  final String roomId;

  const FavoritesToggleEvent(this.userId, this.roomId);

  @override
  List<Object?> get props => [userId, roomId];
}

class FavoritesAddEvent extends FavoritesEvent {
  final String userId;
  final String roomId;

  const FavoritesAddEvent(this.userId, this.roomId);

  @override
  List<Object?> get props => [userId, roomId];
}

class FavoritesRemoveEvent extends FavoritesEvent {
  final String userId;
  final String roomId;

  const FavoritesRemoveEvent(this.userId, this.roomId);

  @override
  List<Object?> get props => [userId, roomId];
}

class FavoritesResetEvent extends FavoritesEvent {}

// States
abstract class FavoritesState extends Equatable {
  const FavoritesState();

  @override
  List<Object?> get props => [];
}

class FavoritesInitial extends FavoritesState {
  const FavoritesInitial();
}

class FavoritesLoading extends FavoritesState {
  const FavoritesLoading();
}

class FavoritesLoaded extends FavoritesState {
  final List<String> favoriteRoomIds;

  const FavoritesLoaded(this.favoriteRoomIds);

  @override
  List<Object?> get props => [favoriteRoomIds];

  bool isFavorite(String roomId) => favoriteRoomIds.contains(roomId);
}

class FavoritesSuccess extends FavoritesState {
  final String message;

  const FavoritesSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class FavoritesFailure extends FavoritesState {
  final String message;

  const FavoritesFailure(this.message);

  @override
  List<Object?> get props => [message];
}

class FavoritesBloc extends Bloc<FavoritesEvent, FavoritesState> {
  final UserRepository userRepository;

  FavoritesBloc({required this.userRepository}) : super(const FavoritesInitial()) {
    on<FavoritesLoadEvent>(_onLoadFavorites);
    on<FavoritesToggleEvent>(_onToggleFavorite);
    on<FavoritesAddEvent>(_onAddFavorite);
    on<FavoritesRemoveEvent>(_onRemoveFavorite);
    on<FavoritesResetEvent>((event, emit) => emit(const FavoritesInitial()));
  }

  Future<void> _onLoadFavorites(
    FavoritesLoadEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    emit(const FavoritesLoading());
    try {
      final user = await userRepository.getUserById(event.userId);
      emit(FavoritesLoaded(user.favoriteRoomIds));
    } catch (e) {
      emit(FavoritesFailure('Failed to load favorites: $e'));
    }
  }

  Future<void> _onToggleFavorite(
    FavoritesToggleEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final user = await userRepository.getUserById(event.userId);
      final currentFavorites = List<String>.from(user.favoriteRoomIds);

      if (currentFavorites.contains(event.roomId)) {
        currentFavorites.remove(event.roomId);
        emit(const FavoritesSuccess('Removed from favorites'));
      } else {
        currentFavorites.add(event.roomId);
        emit(const FavoritesSuccess('Added to favorites'));
      }

      final updatedUser = user.copyWith(favoriteRoomIds: currentFavorites);
      await userRepository.updateUser(event.userId, updatedUser);

      // Re-fetch from repository to ensure the loaded state matches persisted DB data
      final refreshedUser = await userRepository.getUserById(event.userId);
      emit(FavoritesLoaded(refreshedUser.favoriteRoomIds));
    } catch (e) {
      emit(FavoritesFailure('Failed to toggle favorite: $e'));
    }
  }

  Future<void> _onAddFavorite(
    FavoritesAddEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final user = await userRepository.getUserById(event.userId);
      final currentFavorites = List<String>.from(user.favoriteRoomIds);

      if (!currentFavorites.contains(event.roomId)) {
        currentFavorites.add(event.roomId);
        final updatedUser = user.copyWith(favoriteRoomIds: currentFavorites);
        await userRepository.updateUser(event.userId, updatedUser);
        emit(FavoritesLoaded(currentFavorites));
      }
    } catch (e) {
      emit(FavoritesFailure('Failed to add favorite: $e'));
    }
  }

  Future<void> _onRemoveFavorite(
    FavoritesRemoveEvent event,
    Emitter<FavoritesState> emit,
  ) async {
    try {
      final user = await userRepository.getUserById(event.userId);
      final currentFavorites = List<String>.from(user.favoriteRoomIds);

      currentFavorites.remove(event.roomId);
      final updatedUser = user.copyWith(favoriteRoomIds: currentFavorites);
      await userRepository.updateUser(event.userId, updatedUser);

      emit(FavoritesLoaded(currentFavorites));
    } catch (e) {
      emit(FavoritesFailure('Failed to remove favorite: $e'));
    }
  }
}