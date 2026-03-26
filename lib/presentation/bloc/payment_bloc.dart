import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../data/repositories/payment_repository.dart';
import '../../data/datasources/services/payment_service.dart';
import '../../core/utils/exceptions.dart';

// Events
abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

class PaymentCreateLinkEvent extends PaymentEvent {
  final double amount;
  final String description;
  final String? returnUrl;

  const PaymentCreateLinkEvent({
    required this.amount,
    required this.description,
    this.returnUrl,
  });

  @override
  List<Object?> get props => [amount, description, returnUrl];
}

class PaymentCheckStatusEvent extends PaymentEvent {
  final String linkId;

  const PaymentCheckStatusEvent(this.linkId);

  @override
  List<Object?> get props => [linkId];
}

// States
abstract class PaymentState extends Equatable {
  const PaymentState();

  @override
  List<Object?> get props => [];
}

class PaymentInitial extends PaymentState {
  const PaymentInitial();
}

class PaymentLoading extends PaymentState {
  const PaymentLoading();
}

class PaymentLinkGenerated extends PaymentState {
  final PaymentLinkResponse paymentLink;

  const PaymentLinkGenerated(this.paymentLink);

  @override
  List<Object?> get props => [paymentLink];
}

class PaymentFailure extends PaymentState {
  final String message;

  const PaymentFailure(this.message);

  @override
  List<Object?> get props => [message];
}

// BLoC
class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  final PaymentRepository _paymentRepository;

  PaymentBloc(this._paymentRepository) : super(const PaymentInitial()) {
    on<PaymentCreateLinkEvent>(_onCreateLink);
    on<PaymentCheckStatusEvent>(_onCheckStatus);
  }

  Future<void> _onCreateLink(
    PaymentCreateLinkEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoading());
    try {
      final paymentLink = await _paymentRepository.createPaymentLink(
        amount: event.amount,
        description: event.description,
        returnUrl: event.returnUrl,
      );
      emit(PaymentLinkGenerated(paymentLink));
    } on PaymentException catch (e) {
      emit(PaymentFailure(e.message));
    } on AppException catch (e) {
      emit(PaymentFailure(e.message));
    } catch (e) {
      emit(PaymentFailure(e.toString()));
    }
  }

  Future<void> _onCheckStatus(
    PaymentCheckStatusEvent event,
    Emitter<PaymentState> emit,
  ) async {
    emit(const PaymentLoading());
    try {
      final paymentLink = await _paymentRepository.getPaymentLink(event.linkId);
      if (paymentLink.isPaid) {
        emit(PaymentLinkGenerated(paymentLink));
      } else {
        emit(const PaymentFailure('Payment is not yet confirmed. Please try again.'));
      }
    } on PaymentException catch (e) {
      emit(PaymentFailure(e.message));
    } on AppException catch (e) {
      emit(PaymentFailure(e.message));
    } catch (e) {
      emit(PaymentFailure(e.toString()));
    }
  }
}
