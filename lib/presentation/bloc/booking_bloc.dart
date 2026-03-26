import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/booking_repository.dart';
import '../../domain/entities/booking_entity.dart';
import '../../core/utils/exceptions.dart';

// Events
abstract class BookingEvent extends Equatable {
  const BookingEvent();

  @override
  List<Object?> get props => [];
}

class BookingCreateEvent extends BookingEvent {
  final BookingEntity booking;

  const BookingCreateEvent(this.booking);

  @override
  List<Object?> get props => [booking];
}

class BookingFetchUserBookingsEvent extends BookingEvent {
  final String userId;

  const BookingFetchUserBookingsEvent(this.userId);

  @override
  List<Object?> get props => [userId];
}

class BookingFetchByIdEvent extends BookingEvent {
  final String bookingId;

  const BookingFetchByIdEvent(this.bookingId);

  @override
  List<Object?> get props => [bookingId];
}

class BookingUpdateEvent extends BookingEvent {
  final String bookingId;
  final BookingEntity booking;

  const BookingUpdateEvent(this.bookingId, this.booking);

  @override
  List<Object?> get props => [bookingId, booking];
}

class BookingCheckAvailabilityEvent extends BookingEvent {
  final String roomId;
  final DateTime checkIn;
  final DateTime checkOut;

  const BookingCheckAvailabilityEvent(
    this.roomId,
    this.checkIn,
    this.checkOut,
  );

  @override
  List<Object?> get props => [roomId, checkIn, checkOut];
}

class BookingFetchAllEvent extends BookingEvent {
  const BookingFetchAllEvent();
}

class BookingUpdateStatusEvent extends BookingEvent {
  final String bookingId;
  final String newStatus;
  final String? userId;
  final Map<String, dynamic>? extraFields;

  const BookingUpdateStatusEvent(
    this.bookingId,
    this.newStatus, {
    this.userId,
    this.extraFields,
  });

  @override
  List<Object?> get props => [bookingId, newStatus, userId, extraFields];
}

class BookingResetEvent extends BookingEvent {}

// States
abstract class BookingState extends Equatable {
  const BookingState();

  @override
  List<Object?> get props => [];
}

class BookingInitial extends BookingState {
  const BookingInitial();
}

class BookingLoading extends BookingState {
  const BookingLoading();
}

class BookingCreated extends BookingState {
  final BookingEntity booking;

  const BookingCreated(this.booking);

  @override
  List<Object?> get props => [booking];
}

class BookingsLoaded extends BookingState {
  final List<BookingEntity> bookings;

  const BookingsLoaded(this.bookings);

  @override
  List<Object?> get props => [bookings];
}

class BookingLoaded extends BookingState {
  final BookingEntity booking;

  const BookingLoaded(this.booking);

  @override
  List<Object?> get props => [booking];
}

class BookingAvailabilityChecked extends BookingState {
  final bool isAvailable;

  const BookingAvailabilityChecked(this.isAvailable);

  @override
  List<Object?> get props => [isAvailable];
}

class BookingSuccess extends BookingState {
  final String message;

  const BookingSuccess(this.message);

  @override
  List<Object?> get props => [message];
}

class BookingFailure extends BookingState {
  final String message;

  const BookingFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class BookingBloc extends Bloc<BookingEvent, BookingState> {
  final BookingRepository _bookingRepository;

  BookingBloc(this._bookingRepository) : super(const BookingInitial()) {
    on<BookingCreateEvent>(_onCreate);
    on<BookingFetchUserBookingsEvent>(_onFetchUserBookings);
    on<BookingFetchByIdEvent>(_onFetchById);
    on<BookingUpdateEvent>(_onUpdate);
    on<BookingCheckAvailabilityEvent>(_onCheckAvailability);
    on<BookingFetchAllEvent>(_onFetchAll);
    on<BookingUpdateStatusEvent>(_onUpdateStatus);
    on<BookingResetEvent>((event, emit) => emit(const BookingInitial()));
  }

  Future<void> _onCreate(
    BookingCreateEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      final booking = await _bookingRepository.createBooking(event.booking);
      emit(BookingCreated(booking));

      // Refresh the current user's booking list after create.
      if (event.booking.userId.isNotEmpty) {
        final bookings = await _bookingRepository.getUserBookings(event.booking.userId);
        emit(BookingsLoaded(bookings));
      }
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onFetchUserBookings(
    BookingFetchUserBookingsEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      final bookings = await _bookingRepository.getUserBookings(event.userId);
      emit(BookingsLoaded(bookings));
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onFetchById(
    BookingFetchByIdEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      final booking = await _bookingRepository.getBookingById(event.bookingId);
      if (booking != null) {
        emit(BookingLoaded(booking));
      } else {
        emit(const BookingFailure('Booking not found'));
      }
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onUpdate(
    BookingUpdateEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      await _bookingRepository.updateBooking(event.bookingId, event.booking);
      emit(const BookingSuccess('Booking updated successfully'));

      // Refresh by user where possible, or fallback to existing cache.
      if (event.booking.userId.isNotEmpty) {
        final bookings = await _bookingRepository.getUserBookings(event.booking.userId);
        emit(BookingsLoaded(bookings));
      } else {
        final booking = await _bookingRepository.getBookingById(event.bookingId);
        if (booking != null) {
          emit(BookingLoaded(booking));
        }
      }
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onCheckAvailability(
    BookingCheckAvailabilityEvent event,
    Emitter<BookingState> emit,
  ) async {
    try {
      final isAvailable = await _bookingRepository.checkRoomAvailability(
        event.roomId,
        event.checkIn,
        event.checkOut,
      );
      emit(BookingAvailabilityChecked(isAvailable));
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onFetchAll(
    BookingFetchAllEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      final bookings = await _bookingRepository.getAllBookings();
      emit(BookingsLoaded(bookings));
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }

  Future<void> _onUpdateStatus(
    BookingUpdateStatusEvent event,
    Emitter<BookingState> emit,
  ) async {
    emit(const BookingLoading());
    try {
      // Update booking status (uses .set with merge, so safe even if doc doesn't exist)
      await _bookingRepository.updateBookingStatus(
        event.bookingId,
        event.newStatus,
        extraFields: event.extraFields,
      );
      emit(const BookingSuccess('Booking status updated.'));

      // Refresh the list for the current user when possible.
      if (event.userId != null && event.userId!.isNotEmpty) {
        final bookings = await _bookingRepository.getUserBookings(event.userId!);
        emit(BookingsLoaded(bookings));
      } else {
        final bookings = await _bookingRepository.getAllBookings();
        emit(BookingsLoaded(bookings));
      }
    } on AppException catch (e) {
      emit(BookingFailure(e.message));
    } catch (e) {
      emit(BookingFailure(e.toString()));
    }
  }
}
