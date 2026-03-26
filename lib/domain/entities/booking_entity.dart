import 'package:flutter/foundation.dart';

@immutable
class BookingEntity {
  final String id;
  final String userId;
  final String roomId;
  final DateTime checkInDate;
  final DateTime checkOutDate;
  final int numberOfNights;
  final int numberOfGuests;
  final double totalPrice;
  final String status; // 'pending', 'confirmed', 'cancellation_pending', 'completed', 'cancelled'
  final String? specialRequests;
  final String? cancellationReason;
  final String? paymentId;
  final String? paymentStatus; // 'pending', 'completed', 'failed', 'refunded'
  final double? refundAmount;
  final String? refundReceiptUrl;
  final String? refundStatus; // pending, completed
  final double? appliedRefundPercentage;
  final double? estimatedRefundAmount;
  final String? cancellationDeniedReason;
  final DateTime? cancellationRequestedAt;
  final DateTime? cancellationApprovedAt;
  final DateTime? cancellationDeniedAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const BookingEntity({
    required this.id,
    required this.userId,
    required this.roomId,
    required this.checkInDate,
    required this.checkOutDate,
    required this.numberOfNights,
    required this.numberOfGuests,
    required this.totalPrice,
    required this.status,
    this.specialRequests,
    this.cancellationReason,
    this.paymentId,
    this.paymentStatus,
    this.refundAmount,
    this.refundReceiptUrl,
    this.refundStatus,
    this.appliedRefundPercentage,
    this.estimatedRefundAmount,
    this.cancellationDeniedReason,
    this.cancellationRequestedAt,
    this.cancellationApprovedAt,
    this.cancellationDeniedAt,
    this.createdAt,
    this.updatedAt,
  });

  BookingEntity copyWith({
    String? id,
    String? userId,
    String? roomId,
    DateTime? checkInDate,
    DateTime? checkOutDate,
    int? numberOfNights,
    int? numberOfGuests,
    double? totalPrice,
    String? status,
    String? specialRequests,
    String? cancellationReason,
    String? paymentId,
    String? paymentStatus,
    double? refundAmount,
    String? refundReceiptUrl,
    String? refundStatus,
    double? appliedRefundPercentage,
    double? estimatedRefundAmount,
    String? cancellationDeniedReason,
    DateTime? cancellationRequestedAt,
    DateTime? cancellationApprovedAt,
    DateTime? cancellationDeniedAt,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingEntity(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      roomId: roomId ?? this.roomId,
      checkInDate: checkInDate ?? this.checkInDate,
      checkOutDate: checkOutDate ?? this.checkOutDate,
      numberOfNights: numberOfNights ?? this.numberOfNights,
      numberOfGuests: numberOfGuests ?? this.numberOfGuests,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      specialRequests: specialRequests ?? this.specialRequests,
      cancellationReason: cancellationReason ?? this.cancellationReason,
      paymentId: paymentId ?? this.paymentId,
      paymentStatus: paymentStatus ?? this.paymentStatus,
      refundAmount: refundAmount ?? this.refundAmount,
      refundReceiptUrl: refundReceiptUrl ?? this.refundReceiptUrl,
      refundStatus: refundStatus ?? this.refundStatus,
      appliedRefundPercentage: appliedRefundPercentage ?? this.appliedRefundPercentage,
      estimatedRefundAmount: estimatedRefundAmount ?? this.estimatedRefundAmount,
      cancellationDeniedReason: cancellationDeniedReason ?? this.cancellationDeniedReason,
      cancellationRequestedAt: cancellationRequestedAt ?? this.cancellationRequestedAt,
      cancellationApprovedAt: cancellationApprovedAt ?? this.cancellationApprovedAt,
      cancellationDeniedAt: cancellationDeniedAt ?? this.cancellationDeniedAt,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  bool get isPending => status == 'pending';
  bool get isConfirmed => status == 'confirmed';
  bool get isCancellationPending => status == 'cancellation_pending';
  bool get isCompleted => status == 'completed';
  bool get isCancelled => status == 'cancelled';

  bool get isPaidPending => paymentStatus == 'pending';
  bool get isPaidCompleted => paymentStatus == 'completed';
  bool get isPaidFailed => paymentStatus == 'failed';
}
