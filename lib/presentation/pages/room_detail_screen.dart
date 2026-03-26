import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/utils/date_validator.dart';
import '../../core/utils/exceptions.dart';
import '../../domain/entities/room_entity.dart';
import '../../domain/entities/booking_entity.dart';
import '../../data/repositories/booking_repository.dart';
import '../../presentation/bloc/auth_bloc.dart';
import '../../presentation/bloc/booking_bloc.dart';
import '../../presentation/bloc/payment_bloc.dart';

class RoomDetailScreen extends StatefulWidget {
  final RoomEntity room;

  const RoomDetailScreen({
    super.key,
    required this.room,
  });

  @override
  State<RoomDetailScreen> createState() => _RoomDetailScreenState();
}

class _RoomDetailScreenState extends State<RoomDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: true,
      onPopInvoked: (didPop) {
        if (didPop) {
          // Back button was pressed and will pop
          return;
        }
      },
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            // Header with image
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    widget.room.imageUrls.isNotEmpty
                        ? CachedNetworkImage(
                            imageUrl: widget.room.imageUrls[0],
                            fit: BoxFit.cover,
                            placeholder: (context, url) => Container(
                              color: AppColors.neutral200,
                              child: const Center(
                                child: CircularProgressIndicator(),
                            ),
                          ),
                          errorWidget: (context, url, error) => Container(
                            color: AppColors.neutral200,
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 50),
                            ),
                          ),
                        )
                      : Container(
                          color: AppColors.neutral200,
                          child: const Center(
                            child: Icon(Icons.image, size: 50),
                          ),
                        ),
                  // Back button overlay
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    left: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                    ),
                  ),
                  // Rating overlay
                  Positioned(
                    top: MediaQuery.of(context).padding.top + 8,
                    right: 8,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingMd,
                        vertical: AppDimensions.paddingSm,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius:
                            BorderRadius.circular(AppDimensions.radiusLg),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.star, size: 18, color: Colors.amber),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.room.rating} (${widget.room.reviewCount})',
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          // Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingLg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Room name and price
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.room.name,
                              style:
                                  Theme.of(context).textTheme.headlineSmall,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.room.type,
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: AppColors.textSecondary,
                                  ),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        '₱${widget.room.pricePerNight.toStringAsFixed(0)}',
                        style:
                            Theme.of(context).textTheme.headlineSmall?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.bold,
                                ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'per night',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppDimensions.paddingLg),

                  // Description
                  Text(
                    'About',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppDimensions.paddingSm),
                  Text(
                    widget.room.description,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppDimensions.paddingLg),

                  // Amenities
                  Text(
                    'Amenities',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: AppDimensions.paddingSm),
                  Wrap(
                    spacing: AppDimensions.paddingMd,
                    runSpacing: AppDimensions.paddingMd,
                    children: [
                      _buildAmenityChip(
                          context, Icons.bed, '${widget.room.beds} Beds'),
                      _buildAmenityChip(context, Icons.shower,
                          '${widget.room.bathrooms} Bathrooms'),
                      _buildAmenityChip(
                          context, Icons.people, '${widget.room.capacity} Guests'),
                      if (widget.room.amenities.isNotEmpty)
                        for (final amenity in widget.room.amenities)
                          _buildAmenityChip(context, Icons.check_circle, amenity),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.paddingLg),

                  // Availability status
                  Container(
                    padding: const EdgeInsets.all(AppDimensions.paddingMd),
                    decoration: BoxDecoration(
                      color: widget.room.isAvailable
                          ? Colors.green[50]
                          : Colors.red[50],
                      border: Border.all(
                        color: widget.room.isAvailable
                            ? Colors.green
                            : Colors.red,
                      ),
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMd),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          widget.room.isAvailable
                              ? Icons.check_circle
                              : Icons.cancel,
                          color: widget.room.isAvailable
                              ? Colors.green
                              : Colors.red,
                        ),
                        const SizedBox(width: AppDimensions.paddingMd),
                        Expanded(
                          child: Text(
                            widget.room.isAvailable
                                ? 'Room is available for booking'
                                : 'Room is currently unavailable',
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.paddingXl),

                  // Book button
                  if (widget.room.isAvailable)
                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookingScreen(room: widget.room),
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(
                                AppDimensions.radiusLg),
                          ),
                        ),
                        child: const Text(
                          'Book Now',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  const SizedBox(height: AppDimensions.paddingLg),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }

  Widget _buildAmenityChip(
      BuildContext context, IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.paddingMd,
        vertical: AppDimensions.paddingSm,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.neutral300),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.primary),
          const SizedBox(width: 6),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}

// Booking Screen
class BookingScreen extends StatefulWidget {
  final RoomEntity room;

  const BookingScreen({
    super.key,
    required this.room,
  });

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  late DateTime _checkInDate;
  late DateTime _checkOutDate;
  int _numberOfGuests = 1;
  final _specialRequestsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _checkInDate = DateTime.now().add(const Duration(days: 1));
    _checkOutDate = DateTime.now().add(const Duration(days: 2));
  }

  @override
  void dispose() {
    _specialRequestsController.dispose();
    super.dispose();
  }

  int get _numberOfNights =>
      _checkOutDate.difference(_checkInDate).inDays;

  double get _totalPrice =>
      widget.room.pricePerNight * _numberOfNights;

  Future<void> _selectDate(BuildContext context, bool isCheckIn) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: isCheckIn ? _checkInDate : _checkOutDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      try {
        setState(() {
          if (isCheckIn) {
            _checkInDate = picked;
            // Ensure checkout is after checkin
            if (_checkOutDate.isBefore(_checkInDate)) {
              _checkOutDate =
                  _checkInDate.add(const Duration(days: 1));
            }
          } else {
            _checkOutDate = picked;
          }
        });

        // Validate the selected dates
        DateValidator.validateBookingDates(
          checkInDate: _checkInDate,
          checkOutDate: _checkOutDate,
        );
      } on AppException catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.message)),
          );
        }
      }
    }
  }

  void _handleBooking() {
    try {
      // Validate dates using DateValidator
      DateValidator.validateBookingDates(
        checkInDate: _checkInDate,
        checkOutDate: _checkOutDate,
      );

      // Validate guests
      if (_numberOfGuests > widget.room.capacity) {
        throw AppException(
          message: 'Maximum ${widget.room.capacity} guests allowed',
        );
      }

      if (_numberOfGuests < 1) {
        throw AppException(message: 'At least 1 guest required');
      }

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BookingConfirmationScreen(
            room: widget.room,
            checkInDate: _checkInDate,
            checkOutDate: _checkOutDate,
            numberOfGuests: _numberOfGuests,
            numberOfNights: _numberOfNights,
            totalPrice: _totalPrice,
            specialRequests: _specialRequestsController.text,
          ),
        ),
      );
    } on AppException catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.message)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Book Room'),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.paddingLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Room info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                child: Row(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMd),
                      child: widget.room.imageUrls.isNotEmpty
                          ? CachedNetworkImage(
                              imageUrl: widget.room.imageUrls[0],
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            )
                          : Container(
                              width: 80,
                              height: 80,
                              color: AppColors.neutral200,
                              child:
                                  const Icon(Icons.image, size: 40),
                            ),
                    ),
                    const SizedBox(width: AppDimensions.paddingMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.room.name,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '₱${widget.room.pricePerNight.toStringAsFixed(0)}/night',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Check-in date
            Text(
              'Check-in Date',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.paddingSm),
            InkWell(
              onTap: () => _selectDate(context, true),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.neutral300),
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: AppColors.primary),
                    const SizedBox(width: AppDimensions.paddingMd),
                    Text(
                      _formatDate(_checkInDate),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Check-out date
            Text(
              'Check-out Date',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.paddingSm),
            InkWell(
              onTap: () => _selectDate(context, false),
              child: Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.neutral300),
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        color: AppColors.primary),
                    const SizedBox(width: AppDimensions.paddingMd),
                    Text(
                      _formatDate(_checkOutDate),
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Number of nights
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Number of Nights:',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    '$_numberOfNights ${_numberOfNights == 1 ? 'night' : 'nights'}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Number of guests
            Text(
              'Number of Guests',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.paddingSm),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd,
                vertical: AppDimensions.paddingSm,
              ),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.neutral300),
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    onPressed: _numberOfGuests > 1
                        ? () =>
                            setState(() => _numberOfGuests--)
                        : null,
                    icon: const Icon(Icons.remove),
                  ),
                  Text(
                    '$_numberOfGuests',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  IconButton(
                    onPressed: _numberOfGuests < widget.room.capacity
                        ? () =>
                            setState(() => _numberOfGuests++)
                        : null,
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Special requests
            Text(
              'Special Requests (Optional)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.paddingSm),
            TextFormField(
              controller: _specialRequestsController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'e.g., Early check-in, High floor, etc.',
                border: OutlineInputBorder(
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusMd),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXl),

            // Price breakdown
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '₱${widget.room.pricePerNight.toStringAsFixed(0)} x $_numberOfNights nights',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '₱${_totalPrice.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.neutral300),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '₱${_totalPrice.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXl),

            // Continue button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _handleBooking,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                ),
                child: const Text(
                  'Continue to Payment',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLg),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}

// Booking Confirmation Screen
class BookingConfirmationScreen extends StatefulWidget {
  final RoomEntity room;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfGuests;
  final int numberOfNights;
  final double totalPrice;
  final String specialRequests;

  const BookingConfirmationScreen({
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
  State<BookingConfirmationScreen> createState() =>
      _BookingConfirmationScreenState();
}

class _BookingConfirmationScreenState
    extends State<BookingConfirmationScreen> {
  bool _isProcessing = false;
  late String _bookingId;

  @override
  void initState() {
    super.initState();
    _bookingId = const Uuid().v4();
  }

  Future<void> _proceedToPayment() async {
    setState(() => _isProcessing = true);

    try {
      final authState = context.read<AuthBloc>().state;

      if (authState is! AuthSuccess) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('User not authenticated')),
          );
        }
        setState(() => _isProcessing = false);
        return;
      }

      final currentUser = authState.user;
      final bookingRepository = context.read<BookingRepository>();

      // Check room availability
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
          setState(() => _isProcessing = false);
        }
        return;
      }

      // Create booking entity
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
        specialRequests: widget.specialRequests.isNotEmpty ? widget.specialRequests : null,
        paymentStatus: 'pending',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Save booking and trigger payment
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
        setState(() => _isProcessing = false);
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

      // After user returns from PayMongo, mark booking as confirmed
      if (mounted) {
        final authState = context.read<AuthBloc>().state;
        final userId = authState is AuthSuccess ? authState.user.id : null;

        context.read<BookingBloc>().add(
          BookingUpdateStatusEvent(
            _bookingId,
            'confirmed',
            userId: userId,
          ),
        );

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✓ Payment successful! Your room is booked.'),
            backgroundColor: Colors.green,
            duration: Duration(seconds: 3),
          ),
        );

        // Navigate back to home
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
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not open payment link')),
        );
        setState(() => _isProcessing = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Booking Confirmation'),
        centerTitle: true,
      ),
      body: BlocListener<PaymentBloc, PaymentState>(
        listener: (context, paymentState) {
          if (paymentState is PaymentLinkGenerated) {
            // Payment link generated - launch it immediately
            _launchPaymentUrl(paymentState.paymentLink.checkoutUrl);
          } else if (paymentState is PaymentFailure) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Payment Error: ${paymentState.message}'),
                  backgroundColor: Colors.red,
                ),
              );
              setState(() => _isProcessing = false);
            }
          }
        },
        child: BlocListener<BookingBloc, BookingState>(
          listener: (context, bookingState) {
            if (bookingState is BookingCreated) {
              // Booking created successfully - generate payment link
              context.read<PaymentBloc>().add(
                PaymentCreateLinkEvent(
                  amount: widget.totalPrice,
                  description: 'Booking for ${widget.room.name} - ${widget.numberOfNights} night(s)',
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
                setState(() => _isProcessing = false);
              }
            }
          },
          child: _buildContent(context),
        ),
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppDimensions.paddingLg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            // Success icon
            Center(
              child: Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius:
                      BorderRadius.circular(AppDimensions.radiusXl),
                ),
                child: const Icon(Icons.check_circle,
                    size: 40, color: AppColors.primary),
              ),
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Confirmation message
            Center(
              child: Text(
                'Booking Summary',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXl),

            // Room details
            _buildSection(
              context,
              'Room Details',
              [
                _buildRow(context, 'Room', widget.room.name),
                _buildRow(context, 'Room Type', widget.room.type),
                _buildRow(
                    context,
                    'Price per Night',
                    '₱${widget.room.pricePerNight.toStringAsFixed(0)}'),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Stay details
            _buildSection(
              context,
              'Stay Details',
              [
                _buildRow(
                    context,
                    'Check-in',
                    _formatDate(widget.checkInDate)),
                _buildRow(
                    context,
                    'Check-out',
                    _formatDate(widget.checkOutDate)),
                _buildRow(context, 'Number of Nights',
                    '${widget.numberOfNights} night${widget.numberOfNights > 1 ? 's' : ''}'),
                _buildRow(context, 'Guests', '${widget.numberOfGuests}'),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Special requests
            if (widget.specialRequests.isNotEmpty)
              _buildSection(
                context,
                'Special Requests',
                [
                  Container(
                    padding:
                        const EdgeInsets.all(AppDimensions.paddingMd),
                    decoration: BoxDecoration(
                      color: AppColors.neutral100,
                      borderRadius: BorderRadius.circular(
                          AppDimensions.radiusMd),
                    ),
                    child: Text(widget.specialRequests),
                  ),
                ],
              ),
            const SizedBox(height: AppDimensions.paddingLg),

            // Price breakdown
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.1),
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subtotal',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '₱${widget.totalPrice.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Taxes & Fees',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      Text(
                        '₱0.00',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  const Divider(color: AppColors.neutral300),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Total Price',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '₱${widget.totalPrice.toStringAsFixed(0)}',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXl),

            // Payment method info
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.neutral300),
                borderRadius:
                    BorderRadius.circular(AppDimensions.radiusMd),
              ),
              child: Row(
                children: [
                  const Icon(Icons.payment, color: AppColors.secondary),
                  const SizedBox(width: AppDimensions.paddingMd),
                  Expanded(
                    child: Text(
                      'You will be redirected to PayMongo to complete payment',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingXl),

            // Confirm button
            SizedBox(
              width: double.infinity,
              height: 56,
              child: ElevatedButton(
                onPressed: _isProcessing ? null : _proceedToPayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusLg),
                  ),
                ),
                child: _isProcessing
                    ? const SizedBox(
                        height: 24,
                        width: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Colors.white),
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
        ],
      ),
    );
  }

  Widget _buildSection(
      BuildContext context, String title, List<Widget> children) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppDimensions.paddingMd),
        Container(
          padding: const EdgeInsets.all(AppDimensions.paddingMd),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.neutral300),
            borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          ),
          child: Column(
            children: children
                .expand((child) => [
                  child,
                  const Divider(color: AppColors.neutral300),
                ])
                .toList()
              ..removeLast(),
          ),
        ),
      ],
    );
  }

  Widget _buildRow(
      BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(
          vertical: AppDimensions.paddingSm),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }
}
