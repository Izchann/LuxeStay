import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../data/repositories/booking_repository.dart';
import '../../domain/entities/booking_entity.dart';
import '../../domain/entities/room_entity.dart';
import '../../presentation/bloc/auth_bloc.dart';
import '../../presentation/bloc/booking_bloc.dart';
import '../../presentation/bloc/payment_bloc.dart';

class PaymentFlowScreen extends StatefulWidget {
  final RoomEntity room;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfGuests;
  final int numberOfNights;
  final double totalPrice;
  final String specialRequests;

  const PaymentFlowScreen({
    super.key,
    required this.room,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfGuests,
    required this.numberOfNights,
    required this.totalPrice,
    required this.specialRequests,
  });

  @override
  State<PaymentFlowScreen> createState() => _PaymentFlowScreenState();
}

class _PaymentFlowScreenState extends State<PaymentFlowScreen> {
  late String _bookingId;
  bool _paymentInitiated = false;
  String? _currentPaymentLinkId;

  @override
  void initState() {
    super.initState();
    _bookingId = const Uuid().v4();
  }

  void _initiatePayment() async {
    final authState = context.read<AuthBloc>().state;

    if (authState is! AuthSuccess) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('User not authenticated')),
        );
      }
      return;
    }

    setState(() => _paymentInitiated = true);

    try {
      final currentUser = authState.user;
      final bookingRepository = context.read<BookingRepository>();

      // Step 0: Check room availability first
      final isAvailable = await bookingRepository.checkRoomAvailability(
        widget.room.id,
        widget.checkInDate,
        widget.checkOutDate,
      );

      if (!isAvailable) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Room is not available for selected dates'),
              backgroundColor: Colors.red,
            ),
          );
          setState(() => _paymentInitiated = false);
        }
        return;
      }

      // Step 1: Create booking entity with pending status
      // Will be marked as confirmed after payment completes
      final booking = BookingEntity(
        id: _bookingId,
        userId: currentUser.id,
        roomId: widget.room.id,
        checkInDate: widget.checkInDate,
        checkOutDate: widget.checkOutDate,
        numberOfNights: widget.numberOfNights,
        numberOfGuests: widget.numberOfGuests,
        totalPrice: widget.totalPrice,
        status: 'pending',
        specialRequests:
            widget.specialRequests.isNotEmpty ? widget.specialRequests : null,
        paymentStatus: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Step 2: Save booking to Firebase
      // Payment link will be generated after booking is created (see BlocListener)
      if (mounted) {
        context.read<BookingBloc>().add(BookingCreateEvent(booking));
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
          ),
        );
        setState(() => _paymentInitiated = false);
      }
    }
  }

  Future<void> _launchPaymentUrl(String url) async {
    final paymentUrl = Uri.parse(url);
    if (await canLaunchUrl(paymentUrl)) {
      await launchUrl(
        paymentUrl,
        mode: LaunchMode.externalApplication,
      );

      setState(() {
        _paymentInitiated = false;
      });

      if (_currentPaymentLinkId != null) {
        context
            .read<PaymentBloc>()
            .add(PaymentCheckStatusEvent(_currentPaymentLinkId!));
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please complete the payment in PayMongo then verify status.'),
            backgroundColor: Colors.orange,
            duration: Duration(seconds: 4),
          ),
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open payment link')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<PaymentBloc, PaymentState>(
        listener: (context, paymentState) {
          if (paymentState is PaymentLinkGenerated) {
            _currentPaymentLinkId = paymentState.paymentLink.id;

            if (paymentState.paymentLink.isPaid) {
              // immediate success if already paid
              final authState = context.read<AuthBloc>().state;
              if (authState is AuthSuccess) {
                context.read<BookingBloc>().add(
                      BookingUpdateStatusEvent(
                        _bookingId,
                        'confirmed',
                        userId: authState.user.id,
                      ),
                    );
              }
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✓ Payment successful! Your room is booked.'),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 3),
                  ),
                );
                Future.delayed(const Duration(seconds: 3), () {
                  if (mounted) {
                    Navigator.of(context).pushNamedAndRemoveUntil(
                      '/home',
                      (route) => false,
                    );
                  }
                });
              }
            } else {
              // PayMongo not confirmed yet
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Payment pending: please complete payment in PayMongo and verify.'),
                    backgroundColor: Colors.orange,
                    duration: Duration(seconds: 4),
                  ),
                );
              }
              _launchPaymentUrl(paymentState.paymentLink.checkoutUrl);
            }
          } else if (paymentState is PaymentFailure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Payment Error: ${paymentState.message}'),
                  backgroundColor: Colors.red,
                ),
              );
              setState(() => _paymentInitiated = false);
            }
          }
        },
        child: BlocListener<BookingBloc, BookingState>(
          listener: (context, bookingState) {
            if (bookingState is BookingCreated) {
              // Booking created successfully - now generate payment link
              context.read<PaymentBloc>().add(
                    PaymentCreateLinkEvent(
                      amount: widget.totalPrice,
                      description:
                          'Booking for ${widget.room.name} - ${widget.numberOfNights} night(s)',
                    ),
                  );
            } else if (bookingState is BookingFailure) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Booking Error: ${bookingState.message}'),
                    backgroundColor: Colors.red,
                  ),
                );
                setState(() => _paymentInitiated = false);
              }
            }
          },
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(AppDimensions.paddingLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppDimensions.paddingXl),
                Center(
                  child: Container(
                    width: 80,
                    height: 80,
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withValues(alpha: 0.15),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusXl),
                    ),
                    child: const Icon(Icons.check_circle,
                        size: 40, color: AppColors.secondary),
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingLg),
                Center(
                  child: Text(
                    'Ready to Pay',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingXl),
                Text(
                  'Payment Summary',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingMd),
                  decoration: BoxDecoration(
                    color: AppColors.neutral100,
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMd),
                  ),
                  child: Column(
                    children: [
                      _buildPaymentRow(
                        context,
                        'Room',
                        widget.room.name,
                      ),
                      const Divider(color: AppColors.neutral300),
                      _buildPaymentRow(
                        context,
                        'Duration',
                        '${widget.numberOfNights} night${widget.numberOfNights > 1 ? 's' : ''}',
                      ),
                      const Divider(color: AppColors.neutral300),
                      _buildPaymentRow(
                        context,
                        'Guests',
                        '${widget.numberOfGuests}',
                      ),
                      const Divider(color: AppColors.neutral300),
                      _buildPaymentRow(
                        context,
                        'Price per Night',
                        '₱${widget.room.pricePerNight.toStringAsFixed(0)}',
                      ),
                      const Divider(color: AppColors.neutral300),
                      _buildPaymentRow(
                        context,
                        'Total Amount',
                        '₱${widget.totalPrice.toStringAsFixed(0)}',
                        isTotal: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingXl),
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingMd),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.secondary),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusMd),
                    color: AppColors.secondary.withValues(alpha: 0.05),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.payment, color: AppColors.secondary),
                      const SizedBox(width: AppDimensions.paddingMd),
                      Expanded(
                        child: Text(
                          'You will be redirected to PayMongo to complete payment securely.',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingXl),
                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _paymentInitiated ? null : _initiatePayment,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLg),
                      ),
                    ),
                    child: _paymentInitiated
                        ? const SizedBox(
                            height: 24,
                            width: 24,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : const Text(
                            'Proceed to PayMongo Payment',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingLg),
                if (_currentPaymentLinkId != null)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () {
                        context.read<PaymentBloc>().add(
                              PaymentCheckStatusEvent(_currentPaymentLinkId!),
                            );
                      },
                      child: const Text('Verify payment status'),
                    ),
                  ),
                const SizedBox(height: AppDimensions.paddingSm),
                TextButton(
                  onPressed: _paymentInitiated
                      ? null
                      : () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPaymentRow(
    BuildContext context,
    String label,
    String value, {
    bool isTotal = false,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppDimensions.paddingSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium
                : Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: isTotal
                ? Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    )
                : Theme.of(context).textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
          ),
        ],
      ),
    );
  }
}
