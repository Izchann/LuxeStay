import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/utils/page_transitions.dart';
import 'package:hotel_reservation_app/core/utils/responsive_layout.dart';
import 'package:hotel_reservation_app/presentation/pages/notifications_screen.dart';

/// Dashboard stat card for displaying key metrics
class DashboardStatCard extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color color;
  final String? trend;
  final VoidCallback? onTap;

  const DashboardStatCard({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    this.trend,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: AppColors.neutral200,
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(height: 16),
              Text(
                label,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.w500,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              if (trend != null) ...[
                const SizedBox(height: 8),
                Text(
                  trend!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.success,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Quick action card for admin dashboard
class QuickActionCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const QuickActionCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                color.withOpacity(0.1),
                color.withOpacity(0.05),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: color.withOpacity(0.2),
              width: 1,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, color: color, size: 32),
              const SizedBox(height: 12),
              Text(
                title,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Admin dashboard overview widget
class AdminDashboardOverview extends StatelessWidget {
  final Function(String)? onNavigate;

  const AdminDashboardOverview({super.key, this.onNavigate});

  @override
  Widget build(BuildContext context) {
    final isMobile = ResponsiveBreakpoints.isMobile(context);
    final isTablet = ResponsiveBreakpoints.isTablet(context);
    final gridColumns = ResponsiveBreakpoints.getGridColumns(context);

    return SingleChildScrollView(
      padding: EdgeInsets.all(
        ResponsiveBreakpoints.getHorizontalPadding(context),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome Section
          Padding(
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Welcome back, Admin',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Here\'s what\'s happening with your hotel bookings today.',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),

          // Key Metrics
          Text(
            'Key Metrics',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: gridColumns,
            mainAxisSpacing: 16,
            crossAxisSpacing: 16,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: isMobile ? 1.8 : 1.5,
            children: const [
              DashboardStatCard(
                label: 'Total Bookings',
                value: '24',
                icon: Icons.calendar_today,
                color: AppColors.primary,
                trend: '+12% from last week',
              ),
              DashboardStatCard(
                label: 'Revenue Today',
                value: '\$2,450',
                icon: Icons.trending_up,
                color: AppColors.success,
                trend: '+8% from yesterday',
              ),
              DashboardStatCard(
                label: 'Rooms Available',
                value: '8/24',
                icon: Icons.hotel,
                color: Colors.orange,
                trend: '34% occupancy',
              ),
              DashboardStatCard(
                label: 'Active Guests',
                value: '16',
                icon: Icons.people,
                color: AppColors.secondary,
                trend: '+4 check-ins today',
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: isMobile ? 1 : (isTablet ? 2 : 4),
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: isMobile ? 3 : 1.2,
            children: [
              QuickActionCard(
                title: 'Add Room',
                subtitle: 'Create new room',
                icon: Icons.add_location,
                color: AppColors.primary,
                onTap: () {
                  onNavigate?.call('/admin/rooms');
                },
              ),
              QuickActionCard(
                title: 'View Bookings',
                subtitle: 'Manage reservations',
                icon: Icons.calendar_month,
                color: Colors.blue,
                onTap: () {
                  onNavigate?.call('/admin/bookings');
                },
              ),
              QuickActionCard(
                title: 'User Accounts',
                subtitle: 'Manage users',
                icon: Icons.group_add,
                color: Colors.green,
                onTap: () {
                  onNavigate?.call('/admin/users');
                },
              ),
              QuickActionCard(
                title: 'Reports',
                subtitle: 'View analytics',
                icon: Icons.assessment,
                color: Colors.purple,
                onTap: () {
                  onNavigate?.call('/admin/reports');
                },
              ),
            ],
          ),

          const SizedBox(height: 32),

          // Recent Activity
          Row(
            children: [
              Expanded(
                child: Text(
                  'Recent Activity',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).push(
                    PageTransitions.slideUpTransition(const NotificationsScreen()),
                  );
                },
                child: const Text('View all notifications'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: AppColors.neutral200,
                width: 1,
              ),
            ),
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('activity')
                  .orderBy('createdAt', descending: true)
                  .limit(8)
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Padding(
                    padding: const EdgeInsets.all(24),
                    child: Center(child: Text('Error loading activity: ${snapshot.error}')),
                  );
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: CircularProgressIndicator()),
                  );
                }

                final docs = snapshot.data?.docs ?? [];
                if (docs.isEmpty) {
                  return const Padding(
                    padding: EdgeInsets.all(24),
                    child: Center(child: Text('No recent activity yet')),
                  );
                }

                return ListView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: docs.length,
                  itemBuilder: (context, index) {
                    final document = docs[index];
                    final data = document.data() as Map<String, dynamic>;
                    final message = data['message']?.toString() ?? 'Activity';
                    final status = data['status']?.toString() ?? 'unknown';
                    final bookingId = data['bookingId']?.toString() ?? '';
                    final timestamp = data['createdAt'] is int
                        ? DateTime.fromMillisecondsSinceEpoch(data['createdAt'] as int)
                        : DateTime.now();

                    IconData icon;
                    if (status == 'cancelled') {
                      icon = Icons.cancel;
                    } else if (status == 'confirmed') {
                      icon = Icons.check_circle;
                    } else if (status == 'pending') {
                      icon = Icons.bookmark;
                    } else {
                      icon = Icons.history;
                    }

                    return ExpansionTile(
                      leading: Icon(icon, color: AppColors.primary),
                      title: Text(message),
                      subtitle: Text(_timeAgo(timestamp)),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (bookingId.isNotEmpty)
                                Text('Booking: #${bookingId.substring(0, 8).toUpperCase()}'),
                              Text('Status: ${status.toUpperCase()}'),
                              if (data['metadata'] != null)
                                Text('Details: ${data['metadata'].toString()}'),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

String _timeAgo(DateTime dateTime) {
  final difference = DateTime.now().difference(dateTime);

  if (difference.inMinutes < 1) return 'Just now';
  if (difference.inHours < 1) return '${difference.inMinutes} min ago';
  if (difference.inDays < 1) return '${difference.inHours} hrs ago';
  if (difference.inDays < 7) return '${difference.inDays} days ago';

  return '${(difference.inDays / 7).floor()} wk ago';
}
