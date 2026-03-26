import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hotel_reservation_app/core/constants/app_colors.dart';
import 'package:hotel_reservation_app/core/constants/app_icons.dart';
import 'package:hotel_reservation_app/presentation/bloc/booking_bloc.dart';
import '../../../domain/entities/booking_entity.dart';

class RevenueReportsScreen extends StatefulWidget {
  const RevenueReportsScreen({super.key});

  @override
  State<RevenueReportsScreen> createState() => _RevenueReportsScreenState();
}

class _RevenueReportsScreenState extends State<RevenueReportsScreen> {
  String _selectedPeriod = 'Month';

  @override
  void initState() {
    super.initState();
    context.read<BookingBloc>().add(const BookingFetchAllEvent());
  }

  List<String> get _periodOptions => ['Week', 'Month', 'Quarter', 'Year'];

  List<RevenuePoint> _buildTrendPoints(List<BookingEntity> bookings) {
    final DateTime now = DateTime.now();
    final paidBookings = bookings
        .where((b) => b.paymentStatus == 'completed' || b.status == 'completed')
        .toList();

    if (_selectedPeriod == 'Week') {
      return List.generate(7, (index) {
        final day = DateTime(now.year, now.month, now.day).subtract(Duration(days: 6 - index));
        final dayRevenue = paidBookings
            .where((b) => b.checkInDate.year == day.year && b.checkInDate.month == day.month && b.checkInDate.day == day.day)
            .fold(0.0, (sum, item) => sum + item.totalPrice);
        return RevenuePoint(label: _weekdayLabel(day.weekday), value: dayRevenue);
      });
    }

    if (_selectedPeriod == 'Month') {
      final List<RevenuePoint> points = [];
      final DateTime startDate = now.subtract(const Duration(days: 29));
      for (int week = 0; week < 4; week++) {
        final weekStart = startDate.add(Duration(days: week * 7));
        final weekEnd = weekStart.add(const Duration(days: 6));
        final weekRevenue = paidBookings
            .where((b) => !b.checkInDate.isBefore(weekStart) && !b.checkInDate.isAfter(weekEnd))
            .fold(0.0, (sum, item) => sum + item.totalPrice);
        points.add(RevenuePoint(label: 'W${week + 1}', value: weekRevenue));
      }
      return points;
    }

    if (_selectedPeriod == 'Quarter') {
      final List<RevenuePoint> points = [];
      for (int i = 3; i > 0; i--) {
        final month = DateTime(now.year, now.month - i + 1);
        final monthRevenue = paidBookings
            .where((b) => b.checkInDate.year == month.year && b.checkInDate.month == month.month)
            .fold(0.0, (sum, item) => sum + item.totalPrice);
        points.add(RevenuePoint(label: '${month.month}', value: monthRevenue));
      }
      return points;
    }

    final List<RevenuePoint> points = [];
    for (int i = 11; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i);
      final monthRevenue = paidBookings
          .where((b) => b.checkInDate.year == month.year && b.checkInDate.month == month.month)
          .fold(0.0, (sum, item) => sum + item.totalPrice);
      points.add(RevenuePoint(label: '${month.month}', value: monthRevenue));
    }
    return points;
  }

  String _weekdayLabel(int weekday) {
    switch (weekday) {
      case DateTime.monday:
        return 'Mon';
      case DateTime.tuesday:
        return 'Tue';
      case DateTime.wednesday:
        return 'Wed';
      case DateTime.thursday:
        return 'Thu';
      case DateTime.friday:
        return 'Fri';
      case DateTime.saturday:
        return 'Sat';
      case DateTime.sunday:
        return 'Sun';
      default:
        return '';
    }
  }

  double _calculateOccupancy(List<BookingEntity> bookings) {
    final active = bookings.where((b) => b.status == 'confirmed' || b.status == 'completed').length;
    final total = bookings.length;
    if (total == 0) return 0;
    return (active / total) * 100;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Revenue Reports'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      body: BlocBuilder<BookingBloc, BookingState>(
        builder: (context, state) {
          if (state is BookingLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state is BookingFailure) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(state.message, style: const TextStyle(color: Colors.red)),
              ),
            );
          }

          if (state is BookingsLoaded) {
            final all = state.bookings;
            final successful = all.where((b) => b.paymentStatus == 'completed' || b.status == 'completed').toList();
            final totalRevenue = successful.fold(0.0, (sum, item) => sum + item.totalPrice);
            final totalBookings = successful.length;
            final averageBookingValue = totalBookings > 0 ? totalRevenue / totalBookings : 0;
            final occupancyRate = _calculateOccupancy(all);
            final statusCounts = <String, int>{};
            for (var b in all) {
              statusCounts[b.status] = (statusCounts[b.status] ?? 0) + 1;
            }

            final topRooms = <String, double>{};
            for (var b in successful) {
              topRooms[b.roomId] = (topRooms[b.roomId] ?? 0) + b.totalPrice;
            }
            final topRoomEntries = topRooms.entries.toList()..sort((a, b) => b.value.compareTo(a.value));

            final trendPoints = _buildTrendPoints(all);

            return Padding(
              padding: const EdgeInsets.all(16),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('Performance Overview', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold)),
                        Row(
                          children: _periodOptions.map((period) {
                            final isActive = _selectedPeriod == period;
                            return Padding(
                              padding: const EdgeInsets.only(left: 8),
                              child: ChoiceChip(
                                label: Text(period),
                                selected: isActive,
                                selectedColor: AppColors.primary,
                                onSelected: (_) {
                                  setState(() {
                                    _selectedPeriod = period;
                                  });
                                },
                                labelStyle: TextStyle(color: isActive ? Colors.white : AppColors.textPrimary),
                                backgroundColor: AppColors.surface,
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        _buildStatCard('Total Revenue', '\$${totalRevenue.toStringAsFixed(2)}', AppIcons.hotel, AppColors.success),
                        _buildStatCard('Total Bookings', '$totalBookings', AppIcons.bookings, AppColors.primary),
                        _buildStatCard('Avg Booking Value', '\$${averageBookingValue.toStringAsFixed(2)}', AppIcons.profile, AppColors.tertiary),
                        _buildStatCard('Occupancy', '${occupancyRate.toStringAsFixed(1)}%', AppIcons.analytics, AppColors.warning),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _buildRevenueChart(trendPoints),
                    const SizedBox(height: 24),
                    _buildStatusSection(statusCounts),
                    const SizedBox(height: 24),
                    _buildTopRooms(topRoomEntries),
                  ],
                ),
              ),
            );
          }

          return const Center(child: Text('No data available.'));
        },
      ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      width: MediaQuery.of(context).size.width >= 860 ? 220 : null,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral200),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: color.withOpacity(0.15), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 20),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary)),
                const SizedBox(height: 4),
                Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildRevenueChart(List<RevenuePoint> points) {
    final max = points.map((e) => e.value).fold<double>(0, (prev, e) => e > prev ? e : prev);
    final effectiveMax = max > 0 ? max : 1;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Revenue Trend', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          SizedBox(
            height: 220,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: points.map((point) {
                final barHeight = (point.value / effectiveMax) * 170;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('\$${point.value.toStringAsFixed(0)}', style: Theme.of(context).textTheme.bodySmall),
                      const SizedBox(height: 6),
                      Container(
                        height: barHeight,
                        width: 22,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(point.label, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusSection(Map<String, int> statusCounts) {
    final total = statusCounts.values.fold<int>(0, (sum, item) => sum + item);
    final entries = statusCounts.entries.toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Booking Status Breakdown', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          ...entries.map((entry) {
            final double perc = total > 0 ? (entry.value / total) : 0.0;
            final color = _statusColor(entry.key);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('${entry.key[0].toUpperCase()}${entry.key.substring(1)}', style: Theme.of(context).textTheme.bodyLarge),
                      Text('${entry.value} (${(perc * 100).toStringAsFixed(1)}%)', style: Theme.of(context).textTheme.bodyLarge),
                    ],
                  ),
                  const SizedBox(height: 6),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      minHeight: 10,
                      value: perc,
                      color: color,
                      backgroundColor: AppColors.neutral200,
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'pending':
        return AppColors.warning;
      case 'confirmed':
        return AppColors.primary;
      case 'completed':
        return AppColors.success;
      case 'cancelled':
      case 'cancellation_pending':
        return AppColors.error;
      default:
        return AppColors.info;
    }
  }

  Widget _buildTopRooms(List<MapEntry<String, double>> topRooms) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.neutral200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Top Rooms by Revenue', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 14),
          ...topRooms.take(5).map((entry) {
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: AppColors.primary.withOpacity(0.15),
                child: Text('${topRooms.indexOf(entry) + 1}', style: TextStyle(color: AppColors.primary)),
              ),
              title: Text('Room ${entry.key}', style: Theme.of(context).textTheme.bodyLarge),
              trailing: Text('\$${entry.value.toStringAsFixed(2)}', style: Theme.of(context).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold)),
            );
          }).toList(),
        ],
      ),
    );
  }
}

class RevenuePoint {
  final String label;
  final double value;

  RevenuePoint({required this.label, required this.value});
}
