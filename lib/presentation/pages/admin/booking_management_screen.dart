import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/booking_bloc.dart';

class BookingManagementScreen extends StatefulWidget {
  const BookingManagementScreen({super.key});

  @override
  State<BookingManagementScreen> createState() =>
      _BookingManagementScreenState();
}

class _BookingManagementScreenState extends State<BookingManagementScreen>
    with SingleTickerProviderStateMixin {
  String _filterStatus = 'All';
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    context.read<BookingBloc>().add(const BookingFetchAllEvent());
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Bookings',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: 'Refresh bookings',
                  onPressed: () {
                    context.read<BookingBloc>().add(const BookingFetchAllEvent());
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Booking list refreshed')),
                    );
                  },
                ),
              ],
            ),
          ),
          TabBar(
            controller: _tabController,
            tabs: const [
              Tab(text: 'All Bookings'),
              Tab(text: 'Cancellation Requests'),
            ],
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                _buildAllBookingsTab(),
                _buildCancellationRequestsTab(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAllBookingsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildFilterChip('All'),
                _buildFilterChip('Pending'),
                _buildFilterChip('Confirmed'),
                _buildFilterChip('Completed'),
                _buildFilterChip('Cancelled'),
              ],
            ),
          ),
        ),
        Expanded(
          child: BlocBuilder<BookingBloc, BookingState>(
            builder: (context, state) {
              if (state is BookingLoading) {
                return const Center(child: CircularProgressIndicator());
              }

              if (state is BookingFailure) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('Error: ${state.message}'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => context
                            .read<BookingBloc>()
                            .add(const BookingFetchAllEvent()),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                );
              }

              if (state is BookingsLoaded) {
                var bookings = state.bookings
                    .where((b) => b.status != 'cancellation_pending')
                    .toList();

                // Filter by status
                if (_filterStatus != 'All') {
                  bookings = bookings
                      .where((b) =>
                          b.status.toLowerCase() ==
                          _filterStatus.toLowerCase())
                      .toList();
                }

                if (bookings.isEmpty) {
                  return const Center(
                    child: Text('No bookings found'),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: bookings.length,
                  itemBuilder: (context, index) {
                    final booking = bookings[index];
                    return _buildBookingCard(context, booking);
                  },
                );
              }

              return const Center(child: Text('No data'));
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCancellationRequestsTab() {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        if (state is BookingLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is BookingFailure) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Error: ${state.message}'),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => context
                      .read<BookingBloc>()
                      .add(const BookingFetchAllEvent()),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (state is BookingsLoaded) {
          final cancellationRequests =
              state.bookings.where((b) => b.status == 'cancellation_pending').toList();

          if (cancellationRequests.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.done_all, size: 64, color: Colors.grey[300]),
                  const SizedBox(height: 16),
                  const Text('No pending cancellation requests'),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: cancellationRequests.length,
            itemBuilder: (context, index) {
              final booking = cancellationRequests[index];
              return _buildCancellationRequestCard(context, booking);
            },
          );
        }

        return const Center(child: Text('No data'));
      },
    );
  }

  Widget _buildBookingCard(BuildContext context, var booking) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ExpansionTile(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Booking #${booking.id.substring(0, 8).toUpperCase()}',
              style: Theme.of(context)
                  .textTheme
                  .titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  booking.status,
                  style: TextStyle(
                    color: _getStatusColor(booking.status),
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '₱${booking.totalPrice.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.green,
                  ),
                ),
              ],
            ),
          ],
        ),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoRow('Guest ID', booking.userId),
                _buildInfoRow('Room ID', booking.roomId),
                _buildInfoRow(
                  'Check-in',
                  booking.checkInDate.toString().split(' ')[0],
                ),
                _buildInfoRow(
                  'Check-out',
                  booking.checkOutDate.toString().split(' ')[0],
                ),
                _buildInfoRow(
                  'Guests',
                  booking.numberOfGuests.toString(),
                ),
                _buildInfoRow(
                  'Special Requests',
                  booking.specialRequests ?? 'None',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _showStatusChangeDialog(
                          context,
                          booking.id,
                          booking.status,
                          booking.userId,
                        ),
                        child: const Text('Change Status'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancellationRequestCard(BuildContext context, var booking) {
    final refundPercentage = booking.appliedRefundPercentage ?? _calculateDefaultRefundPercentage(booking.checkInDate);
    final refundAmount = booking.estimatedRefundAmount ?? (booking.totalPrice * refundPercentage / 100);

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      color: Colors.orange.withValues(alpha: 0.05),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Booking #${booking.id.substring(0, 8).toUpperCase()}',
                      style: Theme.of(context)
                          .textTheme
                          .titleMedium
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Guest: ${booking.userId}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.orange,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'PENDING REVIEW',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildInfoRow('Check-in', booking.checkInDate.toString().split(' ')[0]),
            _buildInfoRow('Check-out', booking.checkOutDate.toString().split(' ')[0]),
            _buildInfoRow('Total Price', '₱${booking.totalPrice.toStringAsFixed(2)}'),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Cancellation Reason:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    booking.cancellationReason ?? 'No reason provided',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Estimated Refund:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${refundPercentage.toStringAsFixed(0)}% - ₱${refundAmount.toStringAsFixed(2)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.green,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    icon: const Icon(Icons.close),
                    label: const Text('Deny'),
                    onPressed: () => _showDenyDialog(context, booking),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.red,
                      side: const BorderSide(color: Colors.red),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton.icon(
                    icon: const Icon(Icons.check),
                    label: const Text('Approve'),
                    onPressed: () => _approveCancellation(
                      context,
                      booking.id,
                      refundAmount,
                      refundPercentage,
                      booking.userId,
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _approveCancellation(
    BuildContext context,
    String bookingId,
    double refundAmount,
    double refundPercentage,
    String userId,
  ) {
    context.read<BookingBloc>().add(
          BookingUpdateStatusEvent(
            bookingId,
            'cancelled',
            userId: userId,
            extraFields: {
              'refundAmount': refundAmount,
              'appliedRefundPercentage': refundPercentage,
              'refundStatus': 'in_progress',
              'paymentStatus': 'refunded',
              'cancellationApprovedAt': DateTime.now().millisecondsSinceEpoch,
              'refundProcessedAt': DateTime.now().millisecondsSinceEpoch,
              'notificationSentAt': DateTime.now().millisecondsSinceEpoch,
              'notificationType': 'cancellation_approved',
            },
          ),
        );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text('Cancellation approved. Refund initiated. User notified.'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showDenyDialog(BuildContext context, var booking) {
    final noteController = TextEditingController();

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Deny Cancellation Request'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Please provide a note for the guest:'),
            const SizedBox(height: 12),
            TextField(
              controller: noteController,
              decoration: InputDecoration(
                hintText: 'Reason for denial...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
                contentPadding: const EdgeInsets.all(12),
              ),
              maxLines: 3,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<BookingBloc>().add(
                    BookingUpdateStatusEvent(
                      booking.id,
                      'confirmed',
                      userId: booking.userId,
                      extraFields: {
                        'cancellationDeniedReason': noteController.text.trim(),
                        'cancellationDeniedAt':
                            DateTime.now().millisecondsSinceEpoch,
                      },
                    ),
                  );
              Navigator.pop(dialogContext);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Cancellation request denied.'),
                  backgroundColor: Colors.orange,
                ),
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Deny'),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(String status) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: FilterChip(
        label: Text(status),
        selected: _filterStatus == status,
        onSelected: (selected) {
          setState(() {
            _filterStatus = status;
          });
        },
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.grey,
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'pending':
        return Colors.orange;
      case 'confirmed':
        return Colors.blue;
      case 'cancellation_pending':
        return Colors.orange;
      case 'completed':
        return Colors.green;
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  int _calculateDefaultRefundPercentage(DateTime checkInDate) {
    final daysUntilCheckIn = checkInDate.difference(DateTime.now()).inDays;

    if (daysUntilCheckIn >= 3) {
      return 100;
    } else if (daysUntilCheckIn >= 1) {
      return 70;
    } else {
      return 50;
    }
  }

  void _showStatusChangeDialog(
      BuildContext context, String bookingId, String currentStatus, String userId) {
    final statuses = ['Pending', 'Confirmed', 'Completed', 'Cancelled'];
    // Capitalize currentStatus to match the dialog options
    final currentStatusCapitalized = currentStatus[0].toUpperCase() + currentStatus.substring(1);
    String? selectedStatus = currentStatusCapitalized;

    showDialog(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Change Booking Status'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: statuses
                .map(
                  (status) => RadioListTile(
                    title: Text(status),
                    value: status,
                    selected: status == selectedStatus,
                    onChanged: (value) {
                      setState(() {
                        selectedStatus = value;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (selectedStatus != null && selectedStatus!.toLowerCase() != currentStatus) {
                  context
                      .read<BookingBloc>()
                      .add(BookingUpdateStatusEvent(bookingId, selectedStatus!.toLowerCase(), userId: userId));
                  Navigator.pop(dialogContext);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Status updated to $selectedStatus'),
                    ),
                  );
                } else {
                  Navigator.pop(dialogContext);
                }
              },
              child: const Text('Update'),
            ),
          ],
        ),
      ),
    );
  }
}
