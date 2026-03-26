import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_dimensions.dart';
import 'package:hotel_reservation_app/presentation/bloc/auth_bloc.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  bool _notificationsMarkedAsRead = false;

  /// Mark all notifications as read when screen is opened
  Future<void> _markAllNotificationsAsRead(String userId) async {
    if (_notificationsMarkedAsRead) return; // Prevent multiple calls
    
    try {
      final bookings = await _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .get();

      // Batch updates for better performance
      WriteBatch batch = _firestore.batch();
      int updateCount = 0;

      for (var doc in bookings.docs) {
        final data = doc.data();
        final isRead = data['notificationRead'] ?? false;
        
        // Only update if not already read
        if (!isRead) {
          batch.update(doc.reference, {
            'notificationRead': true,
            'notificationReadAt': DateTime.now().millisecondsSinceEpoch,
          });
          updateCount++;
        }
      }

      // Only commit if there are updates
      if (updateCount > 0) {
        await batch.commit();
        _notificationsMarkedAsRead = true;
        debugPrint('Marked $updateCount notifications as read');
      }
    } catch (e) {
      debugPrint('Error marking notifications as read: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    // Mark all notifications as read when this screen is first opened
    Future.microtask(() {
      if (mounted) {
        final authState = context.read<AuthBloc>().state;
        if (authState is AuthSuccess) {
          _markAllNotificationsAsRead(authState.user.id);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications & Updates'),
        elevation: 0,
      ),
      body: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          if (state is! AuthSuccess) {
            return const Center(
              child: Text('Please sign in to view notifications'),
            );
          }

          return StreamBuilder<QuerySnapshot>(
            stream: _firestore
                .collection('bookings')
                .where('userId', isEqualTo: state.user.id)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.hasError) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: AppColors.neutral300,
                      ),
                      const SizedBox(height: AppDimensions.paddingMd),
                      Text(
                        'Error loading notifications',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        snapshot.error.toString(),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: AppColors.neutral300,
                      ),
                      const SizedBox(height: AppDimensions.paddingMd),
                      Text(
                        'No notifications yet',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                );
              }

              final bookings = snapshot.data!.docs;

              // Filter for booking notifications (all valid statuses)
              final notifications = bookings.where((doc) {
                final data = (doc.data() as Map<String, dynamic>);
                final status = (data['status'] ?? '').toString();
                
                // Include any booking with a status, or bookings without status
                return status.isNotEmpty;
              }).toList();

              // Sort by the newest notification-first, using notificationSentAt, updatedAt, createdAt fallbacks.
              notifications.sort((a, b) {
                final aData = (a.data() as Map<String, dynamic>);
                final bData = (b.data() as Map<String, dynamic>);

                final aTime = (aData['notificationSentAt'] ?? aData['updatedAt'] ?? aData['createdAt'] ?? 0) as dynamic;
                final bTime = (bData['notificationSentAt'] ?? bData['updatedAt'] ?? bData['createdAt'] ?? 0) as dynamic;

                int aTimestamp = 0;
                int bTimestamp = 0;

                if (aTime is int) aTimestamp = aTime;
                if (bTime is int) bTimestamp = bTime;

                return bTimestamp.compareTo(aTimestamp);
              });

              if (notifications.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: AppColors.neutral300,
                      ),
                      const SizedBox(height: AppDimensions.paddingMd),
                      Text(
                        'No booking updates yet',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Notifications will appear here when your bookings are confirmed or cancelled',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                itemCount: notifications.length,
                itemBuilder: (context, index) {
                  final notification = notifications[index];
                  final payload = notification.data() as Map<String, dynamic>;
                  final status = payload['status'] ?? 'pending';

                  if (status == 'confirmed') {
                    return _buildConfirmedNotification(context, payload);
                  } else if (status == 'cancelled') {
                    return _buildCancelledNotification(context, payload);
                  } else if (status == 'pending') {
                    return _buildPendingNotification(context, payload);
                  } else if (status == 'cancellation_pending') {
                    return _buildCancellationPendingNotification(context, payload);
                  } else if (status == 'completed') {
                    return _buildCompletedNotification(context, payload);
                  }

                  return const SizedBox.shrink();
                },
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildConfirmedNotification(
      BuildContext context, Map<String, dynamic> payload) {
    final roomName = payload['roomName'] ?? 'Room';
    final checkInDate = _parseFirestoreDate(payload['checkInDate']);
    final checkOutDate = _parseFirestoreDate(payload['checkOutDate']);
    final totalPrice = payload['totalPrice'] ?? 0;
    final updatedAt = _parseFirestoreDate(payload['updatedAt']);
    final bookingId = payload['id'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.green.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.green,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking Confirmed ✓',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.green[700],
                        ),
                      ),
                      Text(
                        _formatDateTime(updatedAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Booking Details
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Check-in',
                    _formatDate(checkInDate),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Check-out',
                    _formatDate(checkOutDate),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.credit_card,
                    'Total Amount',
                    '₱${totalPrice.toStringAsFixed(2)}',
                    valueColor: Colors.green,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.confirmation_number,
                    'Booking ID',
                    bookingId.substring(0, 12).toUpperCase(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Confirmation Message
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.08),
                border:
                    Border.all(color: Colors.green.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.green[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your booking is confirmed. Get ready for your stay!',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.green[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancelledNotification(
      BuildContext context, Map<String, dynamic> payload) {
    final roomName = payload['roomName'] ?? 'Room';
    final checkInDate = _parseFirestoreDate(payload['checkInDate']);
    final checkOutDate = _parseFirestoreDate(payload['checkOutDate']);
    final totalPrice = payload['totalPrice'] ?? 0;
    final updatedAt = _parseFirestoreDate(payload['updatedAt']);
    final bookingId = payload['id'] ?? '';
    final refundAmount = payload['refundAmount'] as num?;
    final refundPercentage = payload['appliedRefundPercentage'] as num?;
    final refundStatus = payload['refundStatus'] ?? 'pending';
    final cancellationReason = payload['cancellationReason'] ?? '';
    final notificationType = payload['notificationType'] ?? '';
    final approvedAt = _parseFirestoreDate(payload['cancellationApprovedAt']);

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header with Approval Status
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: notificationType == 'cancellation_approved'
                        ? Colors.green.withValues(alpha: 0.2)
                        : Colors.orange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    notificationType == 'cancellation_approved'
                        ? Icons.check_circle
                        : Icons.cancel_presentation,
                    color: notificationType == 'cancellation_approved'
                        ? Colors.green
                        : Colors.orange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notificationType == 'cancellation_approved'
                            ? 'Cancellation Approved ✓'
                            : 'Booking Cancelled',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: notificationType == 'cancellation_approved'
                              ? Colors.green[700]
                              : Colors.orange[700],
                        ),
                      ),
                      Text(
                        _formatDateTime(updatedAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      if (notificationType == 'cancellation_approved')
                        Text(
                          'Approved: ${_formatDateTime(approvedAt)}',
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Colors.green[700],
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Original Booking Details
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Check-in',
                    _formatDate(checkInDate),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.calendar_today,
                    'Check-out',
                    _formatDate(checkOutDate),
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.credit_card,
                    'Original Amount',
                    '₱${totalPrice.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.confirmation_number,
                    'Booking ID',
                    bookingId.substring(0, 12).toUpperCase(),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Refund Receipt
            if (refundAmount != null && notificationType == 'cancellation_approved')
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.08),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.4),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.receipt_long,
                            color: Colors.green[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Refund Receipt',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildRefundRow(
                      'Refund Percentage',
                      '${refundPercentage?.toStringAsFixed(0)}%',
                    ),
                    const SizedBox(height: 8),
                    _buildRefundRow(
                      'Original Amount',
                      '₱${totalPrice.toStringAsFixed(2)}',
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        border: Border(
                          top: BorderSide(
                            color: Colors.green.withValues(alpha: 0.2),
                          ),
                          bottom: BorderSide(
                            color: Colors.green.withValues(alpha: 0.2),
                          ),
                        ),
                      ),
                      child: _buildRefundRow(
                        'Refund Amount',
                        '₱${refundAmount.toStringAsFixed(2)}',
                        isHighlight: true,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildRefundRow(
                      'Status',
                      refundStatus == 'completed' ? '✓ Completed' : 'In Progress',
                      statusColor: refundStatus == 'completed'
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.blue[700], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Refund will be processed within 3-5 business days',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.blue[700],
                                    fontSize: 11,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else if (refundAmount != null)
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.08),
                  border: Border.all(
                    color: Colors.green.withValues(alpha: 0.4),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.receipt_long,
                            color: Colors.green[700], size: 20),
                        const SizedBox(width: 8),
                        Text(
                          'Refund Ticket',
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    _buildRefundRow(
                      'Refund Percentage',
                      '${refundPercentage?.toStringAsFixed(0)}%',
                    ),
                    const SizedBox(height: 8),
                    _buildRefundRow(
                      'Refund Amount',
                      '₱${refundAmount.toStringAsFixed(2)}',
                      isHighlight: true,
                    ),
                    const SizedBox(height: 8),
                    _buildRefundRow(
                      'Status',
                      refundStatus == 'completed' ? '✓ Completed' : 'In Progress',
                      statusColor: refundStatus == 'completed'
                          ? Colors.green
                          : Colors.orange,
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.blue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.info_outline,
                              color: Colors.blue[700], size: 16),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Refund will be processed within 3-5 business days',
                              style: Theme.of(context)
                                  .textTheme
                                  .bodySmall
                                  ?.copyWith(
                                    color: Colors.blue[700],
                                    fontSize: 11,
                                  ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.1),
                  border:
                      Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Refund details will be calculated and shown here.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
            const SizedBox(height: AppDimensions.paddingMd),

            // Cancellation Reason (if provided)
            if (cancellationReason.isNotEmpty)
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Cancellation Reason:',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cancellationReason,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(
    IconData icon,
    String label,
    String value, {
    Color? valueColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: AppColors.textSecondary, fontSize: 13),
        ),
        const Spacer(),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: valueColor,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  Widget _buildRefundRow(
    String label,
    String value, {
    bool isHighlight = false,
    Color? statusColor,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isHighlight ? 14 : 13,
            fontWeight: isHighlight ? FontWeight.w600 : FontWeight.normal,
            color: isHighlight ? Colors.green[700] : AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isHighlight ? 16 : 13,
            fontWeight: FontWeight.bold,
            color: statusColor ?? (isHighlight ? Colors.green[700] : null),
          ),
        ),
      ],
    );
  }

  Widget _buildPendingNotification(
      BuildContext context, Map<String, dynamic> payload) {
    final roomName = payload['roomName'] ?? 'Room';
    final checkInDate = _parseFirestoreDate(payload['checkInDate']);
    final checkOutDate = _parseFirestoreDate(payload['checkOutDate']);
    final totalPrice = payload['totalPrice'] ?? 0;
    final updatedAt = _parseFirestoreDate(payload['updatedAt']);
    final bookingId = payload['id'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.blue.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.hourglass_bottom,
                    color: Colors.blue,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Booking Submitted',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blue[700],
                        ),
                      ),
                      Text(
                        _formatDateTime(updatedAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.calendar_today, 'Check-in',
                      _formatDate(checkInDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.calendar_today, 'Check-out',
                      _formatDate(checkOutDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.credit_card,
                    'Total Amount',
                    '₱${totalPrice.toStringAsFixed(2)}',
                    valueColor: Colors.blue,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.confirmation_number, 'Booking ID',
                      bookingId.substring(0, 12).toUpperCase()),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: Colors.blue.withValues(alpha: 0.08),
                border: Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.blue[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Your booking is awaiting admin confirmation',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.blue[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCancellationPendingNotification(
      BuildContext context, Map<String, dynamic> payload) {
    final roomName = payload['roomName'] ?? 'Room';
    final checkInDate = _parseFirestoreDate(payload['checkInDate']);
    final checkOutDate = _parseFirestoreDate(payload['checkOutDate']);
    final totalPrice = payload['totalPrice'] ?? 0;
    final updatedAt = _parseFirestoreDate(payload['updatedAt']);
    final bookingId = payload['id'] ?? '';
    final estimatedRefund =
        payload['estimatedRefundAmount'] as num? ?? (totalPrice * 0.7);
    final cancellationReason = payload['cancellationReason'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.deepOrange.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.pending_actions,
                    color: Colors.deepOrange,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cancellation Pending Admin Approval',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.deepOrange[700],
                        ),
                      ),
                      Text(
                        _formatDateTime(updatedAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.calendar_today, 'Check-in',
                      _formatDate(checkInDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.calendar_today, 'Check-out',
                      _formatDate(checkOutDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.credit_card,
                    'Original Amount',
                    '₱${totalPrice.toStringAsFixed(2)}',
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.confirmation_number, 'Booking ID',
                      bookingId.substring(0, 12).toUpperCase()),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: Colors.orange.withValues(alpha: 0.08),
                border: Border.all(
                  color: Colors.orange.withValues(alpha: 0.4),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.receipt_long,
                          color: Colors.orange[700], size: 20),
                      const SizedBox(width: 8),
                      Text(
                        'Estimated Refund',
                        style:
                            Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.orange[700],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildRefundRow(
                    'Estimated Refund Amount',
                    '₱${estimatedRefund.toStringAsFixed(2)}',
                    isHighlight: true,
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.amber.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline,
                            color: Colors.orange[700], size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Awaiting admin review. Final refund amount may vary.',
                            style: Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(
                                  color: Colors.orange[700],
                                  fontSize: 11,
                                ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (cancellationReason.isNotEmpty) ...[
              const SizedBox(height: AppDimensions.paddingMd),
              Container(
                padding: const EdgeInsets.all(AppDimensions.paddingMd),
                decoration: BoxDecoration(
                  color: Colors.grey.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Your Cancellation Reason:',
                      style: Theme.of(context)
                          .textTheme
                          .labelSmall
                          ?.copyWith(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      cancellationReason,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildCompletedNotification(
      BuildContext context, Map<String, dynamic> payload) {
    final roomName = payload['roomName'] ?? 'Room';
    final checkInDate = _parseFirestoreDate(payload['checkInDate']);
    final checkOutDate = _parseFirestoreDate(payload['checkOutDate']);
    final totalPrice = payload['totalPrice'] ?? 0;
    final updatedAt = _parseFirestoreDate(payload['updatedAt']);
    final bookingId = payload['id'] ?? '';

    return Card(
      margin: const EdgeInsets.only(bottom: AppDimensions.paddingMd),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.paddingMd),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.teal.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.check_circle,
                    color: Colors.teal,
                    size: 24,
                  ),
                ),
                const SizedBox(width: AppDimensions.paddingMd),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Stay Completed',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.teal[700],
                        ),
                      ),
                      Text(
                        _formatDateTime(updatedAt),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: AppColors.neutral100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    roomName,
                    style: Theme.of(context)
                        .textTheme
                        .titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.calendar_today, 'Check-in',
                      _formatDate(checkInDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.calendar_today, 'Check-out',
                      _formatDate(checkOutDate)),
                  const SizedBox(height: 8),
                  _buildDetailRow(
                    Icons.credit_card,
                    'Total Amount Paid',
                    '₱${totalPrice.toStringAsFixed(2)}',
                    valueColor: Colors.teal,
                  ),
                  const SizedBox(height: 8),
                  _buildDetailRow(Icons.confirmation_number, 'Booking ID',
                      bookingId.substring(0, 12).toUpperCase()),
                ],
              ),
            ),
            const SizedBox(height: AppDimensions.paddingMd),
            Container(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              decoration: BoxDecoration(
                color: Colors.teal.withValues(alpha: 0.08),
                border: Border.all(color: Colors.teal.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: Colors.teal[700], size: 20),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Thank you for your stay! We hope to see you again.',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: Colors.teal[700],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'just now';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    } else if (difference.inDays < 7) {
      return '${difference.inDays} days ago';
    } else {
      return _formatDate(dateTime);
    }
  }

  DateTime _parseFirestoreDate(dynamic value) {
    if (value is Timestamp) {
      return value.toDate();
    } else if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    } else if (value is String) {
      return DateTime.tryParse(value) ?? DateTime.now();
    } else if (value is DateTime) {
      return value;
    }
    return DateTime.now();
  }
}
