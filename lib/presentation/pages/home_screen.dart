import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_reservation_app/core/constants/app_strings.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_icons.dart';
import 'package:hotel_reservation_app/core/constants/app_assets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:hotel_reservation_app/core/constants/app_dimensions.dart';
import 'package:hotel_reservation_app/core/utils/page_transitions.dart';
import 'package:hotel_reservation_app/presentation/bloc/auth_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/room_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/booking_bloc.dart';
import 'package:hotel_reservation_app/presentation/bloc/favorites_bloc.dart';
import 'package:hotel_reservation_app/domain/entities/booking_entity.dart';
import 'package:hotel_reservation_app/domain/entities/room_entity.dart';
import 'package:hotel_reservation_app/presentation/widgets/room_card.dart';
import 'room_detail_screen.dart';
import 'edit_profile_screen.dart';
import 'change_password_screen.dart';
import 'notifications_screen.dart';
import 'help_support_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  String _bookingFilter = 'active'; // 'active' or 'past'
  bool _hasLoadedBookings = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  void _loadUserData() {
    final authState = context.read<AuthBloc>().state;
    if (authState is AuthSuccess) {
      if (!_hasLoadedBookings) {
        context.read<BookingBloc>().add(BookingFetchUserBookingsEvent(authState.user.id));
        _hasLoadedBookings = true;
      }
      context.read<FavoritesBloc>().add(FavoritesLoadEvent(authState.user.id));
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<RoomBloc>().add(const RoomFetchAllEvent());

    // Load all user-dependent data in case user is already authenticated.
    _loadUserData();
  }

  @override
  void dispose() {
    super.dispose();
  }



  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state is AuthSuccess) {
          _loadUserData();
        }
      },
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBar(
              title: Row(
                children: [
                  SvgPicture.asset(
                    AppAssets.logoSvg,
                    height: 28,
                    width: 28,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  const Text(AppStrings.appName),
                ],
              ),
              elevation: 0,
              actions: [
                // Notification bell icon
                if (state is AuthSuccess)
                  _buildNotificationBell(context, state.user.id),
              ],
            ),
            body: _buildBody(),
            bottomNavigationBar: BottomNavigationBar(
              currentIndex: _selectedIndex,
              onTap: (index) {
                setState(() => _selectedIndex = index);

                // Always refresh when navigating between tabs so favorites and bookings stay in sync.
                _loadUserData();
              },
              items: const [
                BottomNavigationBarItem(icon: Icon(AppIcons.home), label: 'Home'),
                BottomNavigationBarItem(icon: Icon(AppIcons.bookings), label: 'Bookings'),
                BottomNavigationBarItem(icon: Icon(AppIcons.profile), label: 'Profile'),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildNotificationBell(BuildContext context, String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: _firestore
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        // Count unread notifications (bookings with valid status AND notificationRead != true)
        int notificationCount = 0;
        if (snapshot.hasData) {
          notificationCount = snapshot.data!.docs
              .where((doc) {
                final data = doc.data() as Map<String, dynamic>;
                final status = (data['status'] ?? '').toString();
                // notificationRead defaults to false/unread if not set
                final isRead = data['notificationRead'] == true;
                // Count notifications that have a status and are NOT read
                return status.isNotEmpty && !isRead;
              })
              .length;
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingMd),
          child: Stack(
            alignment: Alignment.topRight,
            children: [
              IconButton(
                icon: const Icon(Icons.notifications),
                onPressed: () {
                  Navigator.push(
                    context,
                    PageTransitions.slideUpTransition(const NotificationsScreen()),
                  );
                },
              ),
              if (notificationCount > 0)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: Colors.red,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    constraints: const BoxConstraints(
                      minWidth: 20,
                      minHeight: 20,
                    ),
                    child: Text(
                      notificationCount > 99 ? '99+' : notificationCount.toString(),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBody() {
    switch (_selectedIndex) {
      case 0:
        return _buildHomeTab();
      case 1:
        return _buildBookingsTab();
      case 2:
        return _buildProfileTab();
      default:
        return _buildHomeTab();
    }
  }

  Widget _buildHomeTab() {
    return BlocBuilder<RoomBloc, RoomState>(
      builder: (context, state) {
        if (state is RoomLoading) {
          return const Center(child: CircularProgressIndicator());
        } else if (state is RoomsLoaded) {
          if (state.rooms.isEmpty) {
            return const Center(
              child: Text('No rooms available'),
            );
          }
          return GridView.builder(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              childAspectRatio: 0.65,
              crossAxisSpacing: AppDimensions.paddingMd,
              mainAxisSpacing: AppDimensions.paddingMd,
            ),
            itemCount: state.rooms.length,
            itemBuilder: (context, index) {
              final room = state.rooms[index];
              return RoomCard(
                room: room,
                onTap: () {
                  Navigator.push(
                    context,
                    PageTransitions.slideUpTransition(
                      RoomDetailScreen(room: room),
                    ),
                  );
                },
                onBookTap: () {
                  Navigator.push(
                    context,
                    PageTransitions.slideUpTransition(
                      RoomDetailScreen(room: room),
                    ),
                  );
                },
              );
            },
          );
        } else if (state is RoomFailure) {
          return Center(child: Text(state.message));
        }

        return const Center(child: Text('No rooms available'));
      },
    );
  }

  Widget _buildBookingsTab() {
    return BlocBuilder<BookingBloc, BookingState>(
      builder: (context, state) {
        if (state is BookingInitial) {
          // Try to load user bookings at first render.
          _loadUserData();
          return const Center(child: CircularProgressIndicator());
        }

        return Padding(
          padding: const EdgeInsets.all(AppDimensions.paddingLg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'My Bookings',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: () {
                      final authState = context.read<AuthBloc>().state;
                      if (authState is AuthSuccess) {
                        context.read<BookingBloc>().add(
                          BookingFetchUserBookingsEvent(authState.user.id),
                        );
                      }
                    },
                    tooltip: 'Refresh bookings',
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.paddingLg),
              Expanded(
                child: _buildBookingsContent(context, state),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBookingsContent(BuildContext context, BookingState state) {
    if (state is BookingLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (state is BookingsLoaded) {
      if (state.bookings.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.calendar_month,
                size: 64,
                color: AppColors.neutral300,
              ),
              const SizedBox(height: AppDimensions.paddingLg),
              Text(
                'No bookings yet',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              const SizedBox(height: AppDimensions.paddingSm),
              Text(
                'Start booking rooms to see them here',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.paddingLg),
              ElevatedButton.icon(
                onPressed: () => setState(() => _selectedIndex = 0),
                icon: const Icon(Icons.explore),
                label: const Text('Browse Rooms'),
              ),
            ],
          ),
        );
      }

      // Separate bookings into active and past
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);

      final activeBookings = state.bookings
          .where((b) {
            final status = b.status.toLowerCase();

            // Active statuses: pending, confirmed, cancellation_pending
            const activeStatusSet = {
              'pending',
              'confirmed',
              'cancellation_pending',
            };

            // Cancelled and completed are past states (even if date not past yet)
            if (status == 'cancelled' || status == 'completed') return false;

            // Skip bookings where checkout has passed, then move to past
            if (!b.checkOutDate.isAfter(today)) return false;

            return activeStatusSet.contains(status);
          })
          .toList();
      
      final pastBookings = state.bookings
          .where((b) {
            final status = b.status.toLowerCase();

            // Past due to manual final status
            if (status == 'cancelled' || status == 'completed') return true;

            // Past due to time
            if (!b.checkOutDate.isAfter(today)) return true;

            // Edge-case: treat unknown status as past to avoid showing as active incorrectly
            if (status.isNotEmpty &&
                status != 'pending' &&
                status != 'confirmed' &&
                status != 'cancellation_pending') {
              return true;
            }

            return false;
          })
          .toList();

      // Sort newest-first in each section for UX clarity
      activeBookings.sort((a, b) => b.updatedAt?.compareTo(a.updatedAt ?? DateTime(0)) ?? 0);
      pastBookings.sort((a, b) => b.updatedAt?.compareTo(a.updatedAt ?? DateTime(0)) ?? 0);

      // Determine which bookings to display based on filter
      final displayBookings = _bookingFilter == 'active' ? activeBookings : pastBookings;
      final hasActiveBookings = activeBookings.isNotEmpty;
      final hasPastBookings = pastBookings.isNotEmpty;

      return Column(
        children: [
          // Filter Tabs
          if (hasActiveBookings || hasPastBookings)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.paddingMd,
                vertical: AppDimensions.paddingMd,
              ),
              child: Row(
                children: [
                  if (hasActiveBookings)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _bookingFilter = 'active'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.paddingMd,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: _bookingFilter == 'active'
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            'Active (${activeBookings.length})',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: _bookingFilter == 'active'
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: _bookingFilter == 'active'
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                  if (hasActiveBookings && hasPastBookings)
                    const SizedBox(width: AppDimensions.paddingMd),
                  if (hasPastBookings)
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _bookingFilter = 'past'),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppDimensions.paddingMd,
                          ),
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: _bookingFilter == 'past'
                                    ? AppColors.primary
                                    : Colors.transparent,
                                width: 2,
                              ),
                            ),
                          ),
                          child: Text(
                            'Past (${pastBookings.length})',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  color: _bookingFilter == 'past'
                                      ? AppColors.primary
                                      : AppColors.textSecondary,
                                  fontWeight: _bookingFilter == 'past'
                                      ? FontWeight.bold
                                      : FontWeight.normal,
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          const Divider(color: AppColors.neutral300),

          // Display filtered bookings
          if (displayBookings.isEmpty)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      _bookingFilter == 'active'
                          ? Icons.check_circle_outline
                          : Icons.history,
                      size: 48,
                      color: AppColors.neutral300,
                    ),
                    const SizedBox(height: AppDimensions.paddingMd),
                    Text(
                      _bookingFilter == 'active'
                          ? 'No active bookings'
                          : 'No past bookings',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _bookingFilter == 'active'
                          ? 'All your bookings are complete'
                          : 'You haven\'t completed any bookings yet',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textSecondary,
                          ),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.paddingMd,
                  vertical: AppDimensions.paddingMd,
                ),
                scrollDirection: Axis.horizontal,
                itemCount: displayBookings.length,
                itemBuilder: (context, index) {
                  final booking = displayBookings[index];
                  return Padding(
                    padding: const EdgeInsets.only(right: AppDimensions.paddingMd),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.85,
                      child: _buildBookingCard(context, booking),
                    ),
                  );
                },
              ),
            ),
        ],
      );
    }

    if (state is BookingFailure) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Colors.red.withValues(alpha: 0.5),
            ),
            const SizedBox(height: AppDimensions.paddingLg),
            Text(
              'Error loading bookings',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: AppDimensions.paddingSm),
            Text(
              state.message,
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.paddingLg),
            ElevatedButton(
              onPressed: () {
                // Load bookings
                if (mounted) {
                  final authState = context.read<AuthBloc>().state;
                  if (authState is AuthSuccess) {
                    context.read<BookingBloc>().add(
                          BookingFetchUserBookingsEvent(authState.user.id),
                        );
                  }
                }
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    return const Center(child: Text('No bookings'));
  }

  String _getDisplayStatus(BookingEntity booking) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    // If checkout date has passed, it's completed
    if (!booking.checkOutDate.isAfter(today)) {
      return 'completed';
    }
    
    // If check-in date has passed but checkout hasn't, it's on going
    if (!booking.checkInDate.isAfter(today) && booking.checkOutDate.isAfter(today)) {
      return 'on going';
    }
    
    // Otherwise, return the actual status
    return booking.status;
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'pending':
        return Colors.orange;
      case 'cancellation_pending':
        return Colors.deepOrange;
      case 'confirmed':
        return Colors.green;
      case 'on going':
        return Colors.purple;
      case 'completed':
        return Colors.blue;
      case 'cancelled':
        return Colors.red;
      default:
        return AppColors.textSecondary;
    }
  }

  String _formatDate(DateTime date) {
    return '${date.month}/${date.day}/${date.year}';
  }

  int _getRefundPercentage(DateTime checkInDate) {
    final daysUntilCheckIn = checkInDate.difference(DateTime.now()).inDays;
    
    if (daysUntilCheckIn >= 3) {
      return 100;
    } else if (daysUntilCheckIn >= 1) {
      return 70;
    } else {
      return 50;
    }
  }

  String _getRefundInfo(DateTime checkInDate) {
    final daysUntilCheckIn = checkInDate.difference(DateTime.now()).inDays;
    
    if (daysUntilCheckIn >= 3) {
      return 'Full refund (100%) - More than 3 days until check-in';
    } else if (daysUntilCheckIn >= 1) {
      return '70% refund - 1-2 days until check-in';
    } else if (daysUntilCheckIn >= 0) {
      return '50% refund - Same day as check-in';
    } else {
      return 'No refund - Check-in period already passed';
    }
  }

  void _showCancelDialog(BuildContext context, BookingEntity booking) {
    final reasonController = TextEditingController();
    final refundPercentage = _getRefundPercentage(booking.checkInDate);
    final refundInfo = _getRefundInfo(booking.checkInDate);
    final refundAmount = (booking.totalPrice * refundPercentage / 100).toStringAsFixed(0);
    
    showDialog(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('Cancel Booking'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Are you sure you want to cancel this booking?',
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                
                // Refund Info Box
                Container(
                  padding: const EdgeInsets.all(AppDimensions.paddingMd),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: AppColors.primary, width: 1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Refund Information',
                        style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        refundInfo,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Refund Amount:',
                            style: Theme.of(context).textTheme.labelSmall,
                          ),
                          Text(
                            '₱$refundAmount',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.primary,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                
                const Text(
                  'Cancellation Reason (Required)',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: AppDimensions.paddingSm),
                TextField(
                  controller: reasonController,
                  decoration: InputDecoration(
                    hintText: 'Please tell us why you\'re cancelling...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    contentPadding: const EdgeInsets.all(AppDimensions.paddingMd),
                  ),
                  maxLines: 3,
                  maxLength: 500,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Keep Booking'),
            ),
            TextButton(
              onPressed: () {
                if (reasonController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Please provide a reason for cancellation'),
                      backgroundColor: Colors.orange,
                    ),
                  );
                  return;
                }

                Navigator.of(dialogContext).pop();
                final authState = context.read<AuthBloc>().state;
                final userId = authState is AuthSuccess ? authState.user.id : null;

                // Submit cancellation request to admin for review
                context.read<BookingBloc>().add(
                      BookingUpdateStatusEvent(
                        booking.id,
                        'cancellation_pending',
                        userId: userId,
                        extraFields: {
                          'cancellationReason': reasonController.text.trim(),
                          'appliedRefundPercentage': refundPercentage,
                          'estimatedRefundAmount': double.parse(refundAmount),
                          'cancellationRequestedAt': DateTime.now().millisecondsSinceEpoch,
                        },
                      ),
                    );
                // Show success message
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Cancellation request submitted. Admin review pending. Refund (₱$refundAmount) will be processed once approved.'),
                    backgroundColor: AppColors.warning,
                    duration: const Duration(seconds: 4),
                  ),
                );
              },
              style: TextButton.styleFrom(
                foregroundColor: AppColors.error,
              ),
              child: const Text('Confirm Cancellation'),
            ),
          ],
        );
      },
    );
  }

  Widget _buildBookingCard(BuildContext context, BookingEntity booking) {
    return BlocBuilder<RoomBloc, RoomState>(
      builder: (context, roomState) {
        // Fetch room details only once
        if (roomState is RoomInitial) {
          context.read<RoomBloc>().add(const RoomFetchAllEvent());
          // Return a simple placeholder while loading
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(AppDimensions.paddingMd),
              child: Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: AppDimensions.paddingMd),
                  Text(
                    'Booking #${booking.id.substring(0, 8)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ],
              ),
            ),
          );
        }

        final rooms = roomState is RoomsLoaded ? roomState.rooms : <RoomEntity>[];
        final room = rooms.where((r) => r.id == booking.roomId).firstOrNull;

        return Card(
          margin: const EdgeInsets.only(bottom: AppDimensions.paddingLg),
          child: Padding(
            padding: const EdgeInsets.all(AppDimensions.paddingMd),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with booking ID and status
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Booking #${booking.id.substring(0, 8)}',
                        style: Theme.of(context).textTheme.titleMedium,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.paddingSm,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: _getStatusColor(_getDisplayStatus(booking))
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        _getDisplayStatus(booking).toUpperCase(),
                        style: TextStyle(
                          color: _getStatusColor(_getDisplayStatus(booking)),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingSm),

                // Room details
                if (room != null) ...[
                  Text(
                    room.name,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${room.type} • ${room.capacity} guests • ${room.beds} bed${room.beds > 1 ? 's' : ''}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ] else
                  Text(
                    'Room ID: ${booking.roomId}',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),

                const SizedBox(height: AppDimensions.paddingMd),

                // Dates
                Row(
                  children: [
                    const Icon(Icons.calendar_today,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      '${_formatDate(booking.checkInDate)} - ${_formatDate(booking.checkOutDate)}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Guests and nights
                Row(
                  children: [
                    const Icon(Icons.people,
                        size: 16, color: AppColors.textSecondary),
                    const SizedBox(width: 8),
                    Text(
                      '${booking.numberOfGuests} guest${booking.numberOfGuests > 1 ? 's' : ''} • ${booking.numberOfNights} night${booking.numberOfNights > 1 ? 's' : ''}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.paddingMd),
                const Divider(color: AppColors.neutral300),
                const SizedBox(height: AppDimensions.paddingMd),

                // Price and actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '₱${booking.totalPrice.toStringAsFixed(0)}',
                      style:
                          Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.bold,
                              ),
                    ),
                    if (booking.status == 'pending' || booking.status == 'confirmed')
                      OutlinedButton.icon(
                        onPressed: () => _showCancelDialog(context, booking),
                        icon: const Icon(Icons.cancel, size: 16),
                        label: const Text('Cancel'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          padding: const EdgeInsets.symmetric(
                            horizontal: AppDimensions.paddingMd,
                            vertical: AppDimensions.paddingXs,
                          ),
                        ),
                      )
                    else
                      const SizedBox.shrink(), // On going and completed bookings can't be cancelled
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildProfileTab() {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        return SingleChildScrollView(
          padding: const EdgeInsets.all(AppDimensions.paddingLg),
          child: Column(
            children: [
              if (state is AuthSuccess)
                CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary,
                  backgroundImage: state.user.profileImage != null
                      ? NetworkImage(state.user.profileImage!)
                      : null,
                  child: state.user.profileImage == null
                      ? const Icon(
                          Icons.person,
                          size: 50,
                          color: Colors.white,
                        )
                      : null,
                )
              else
                const CircleAvatar(
                  radius: 50,
                  backgroundColor: AppColors.primary,
                  child: Icon(
                    Icons.person,
                    size: 50,
                    color: Colors.white,
                  ),
                ),
              const SizedBox(height: AppDimensions.paddingLg),
              if (state is AuthSuccess)
                Column(
                  children: [
                    Text(
                      state.user.fullName,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      state.user.email,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    if (state.user.phone != null && state.user.phone!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        state.user.phone!,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                )
              else
                const CircularProgressIndicator(),
              const SizedBox(height: AppDimensions.paddingXl),

              // Favorites Section
              if (state is AuthSuccess) ...[
                BlocBuilder<FavoritesBloc, FavoritesState>(
                  builder: (context, favoritesState) {
                    return BlocBuilder<RoomBloc, RoomState>(
                      builder: (context, roomState) {
                        // Calculate actual favorite rooms that exist in the database
                        final existingFavoriteRooms = favoritesState is FavoritesLoaded
                            ? (roomState is RoomsLoaded
                                ? roomState.rooms
                                    .where((room) => favoritesState.favoriteRoomIds.contains(room.id))
                                    .toList()
                                : <RoomEntity>[])
                            : <RoomEntity>[];

                        return Card(
                          child: Padding(
                            padding: const EdgeInsets.all(AppDimensions.paddingMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      'My Favorites',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    if (favoritesState is FavoritesLoaded)
                                      Text(
                                        '${existingFavoriteRooms.length} room${existingFavoriteRooms.length == 1 ? '' : 's'}',
                                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                  ],
                                ),
                                const SizedBox(height: AppDimensions.paddingMd),
                                if (favoritesState is FavoritesLoading)
                                  const Center(child: CircularProgressIndicator())
                                else if (favoritesState is FavoritesLoaded)
                                  if (existingFavoriteRooms.isEmpty)
                                    Center(
                                      child: Padding(
                                        padding: const EdgeInsets.all(AppDimensions.paddingLg),
                                        child: Column(
                                          children: [
                                            const Icon(
                                              Icons.favorite_border,
                                              size: 48,
                                              color: AppColors.neutral400,
                                            ),
                                            const SizedBox(height: AppDimensions.paddingMd),
                                            Text(
                                              'No favorite rooms yet',
                                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                            ),
                                            const SizedBox(height: 8),
                                            Text(
                                              'Tap the heart icon on rooms to add them here',
                                              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                                color: AppColors.textSecondary,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ],
                                        ),
                                      ),
                                    )
                                  else
                                    SizedBox(
                                      height: 220,
                                      child: ListView.builder(
                                        scrollDirection: Axis.horizontal,
                                        padding: const EdgeInsets.symmetric(horizontal: AppDimensions.paddingSm),
                                        itemCount: existingFavoriteRooms.length,
                                        itemBuilder: (context, index) {
                                          final room = existingFavoriteRooms[index];
                                          return Padding(
                                            padding: const EdgeInsets.only(right: AppDimensions.paddingMd),
                                            child: SizedBox(
                                              width: 160,
                                              child: GestureDetector(
                                                onTap: () {
                                                  Navigator.of(context).push(
                                                    PageTransitions.slideUpTransition(
                                                      RoomDetailScreen(room: room),
                                                    ),
                                                  );
                                                },
                                                child: Card(
                                                  child: Column(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      // Image
                                                      ClipRRect(
                                                        borderRadius: const BorderRadius.only(
                                                          topLeft: Radius.circular(AppDimensions.radiusMd),
                                                          topRight: Radius.circular(AppDimensions.radiusMd),
                                                        ),
                                                        child: room.imageUrls.isNotEmpty
                                                            ? CachedNetworkImage(
                                                                imageUrl: room.imageUrls.first,
                                                                height: 120,
                                                                width: double.infinity,
                                                                fit: BoxFit.cover,
                                                                placeholder: (context, url) => Container(
                                                                  height: 120,
                                                                  color: AppColors.neutral200,
                                                                  child: const Center(
                                                                    child: CircularProgressIndicator(),
                                                                  ),
                                                                ),
                                                                errorWidget: (context, url, error) => Container(
                                                                  height: 120,
                                                                  color: AppColors.neutral200,
                                                                  child: const Center(
                                                                    child: Icon(Icons.image_not_supported),
                                                                  ),
                                                                ),
                                                              )
                                                            : Container(
                                                                height: 120,
                                                                color: AppColors.neutral200,
                                                                child: const Center(
                                                                  child: Icon(Icons.image, size: 30),
                                                                ),
                                                              ),
                                                      ),
                                                      // Content
                                                      Expanded(
                                                        child: Padding(
                                                          padding: const EdgeInsets.all(AppDimensions.paddingSm),
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            children: [
                                                              Text(
                                                                room.name,
                                                                style: Theme.of(context).textTheme.bodyMedium,
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                              ),
                                                              const SizedBox(height: 4),
                                                              Text(
                                                                '₱${room.pricePerNight.toStringAsFixed(0)}/night',
                                                                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                                                  color: AppColors.primary,
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                            ),
                                          );
                                        },
                                      ),
                                    )
                                else if (favoritesState is FavoritesFailure)
                                  Center(
                                    child: Text(
                                      'Error loading favorites: ${favoritesState.message}',
                                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: AppColors.error,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
                const SizedBox(height: AppDimensions.paddingLg),
              ],

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.paddingMd),
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(Icons.edit),
                        title: const Text('Edit Profile'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditProfileScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(color: AppColors.neutral300),
                      ListTile(
                        leading: const Icon(Icons.lock),
                        title: const Text('Change Password'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const ChangePasswordScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(color: AppColors.neutral300),
                      ListTile(
                        leading: const Icon(Icons.notifications),
                        title: const Text('Notifications'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const NotificationsScreen(),
                            ),
                          );
                        },
                      ),
                      const Divider(color: AppColors.neutral300),
                      ListTile(
                        leading: const Icon(Icons.help),
                        title: const Text('Help & Support'),
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const HelpSupportScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.paddingLg),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () async {
                    final shouldLogout = await showDialog<bool>(
                      context: context,
                      builder: (context) {
                        return AlertDialog(
                          title: const Text('Confirm Logout'),
                          content: const Text('Are you sure you want to log out?'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(false),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () => Navigator.of(context).pop(true),
                              style: TextButton.styleFrom(
                                foregroundColor: Colors.red,
                              ),
                              child: const Text('Logout'),
                            ),
                          ],
                        );
                      },
                    );

                    if (shouldLogout == true) {
                      // Reset BLoC states to clear user data
                      context.read<BookingBloc>().add(BookingResetEvent());
                      context.read<FavoritesBloc>().add(FavoritesResetEvent());
                      setState(() {
                        _hasLoadedBookings = false;
                      });
                      context.read<AuthBloc>().add(const AuthLogoutEvent());
                      Navigator.of(context).pushReplacementNamed('/login');
                    }
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
