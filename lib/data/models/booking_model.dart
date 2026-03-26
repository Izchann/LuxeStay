import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import '../../domain/entities/booking_entity.dart';

part 'booking_model.g.dart';

@JsonSerializable()
class BookingModel {
  final String id;
  final String userId;
  final String roomId;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime checkInDate;
  @JsonKey(fromJson: _dateTimeFromJson, toJson: _dateTimeToJson)
  final DateTime checkOutDate;
  final int numberOfNights;
  final int numberOfGuests;
  final double totalPrice;
  final String status;
  final String? specialRequests;
  final String? cancellationReason;
  final String? paymentId;
  final String? paymentStatus;
  final double? refundAmount;
  final String? refundReceiptUrl;
  final String? refundStatus;
  final double? appliedRefundPercentage;
  final double? estimatedRefundAmount;
  final String? cancellationDeniedReason;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? cancellationRequestedAt;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? cancellationApprovedAt;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? cancellationDeniedAt;
  final bool notificationRead;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? createdAt;
  @JsonKey(fromJson: _dateTimeFromJsonNullable, toJson: _dateTimeToJsonNullable)
  final DateTime? updatedAt;

  BookingModel({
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
    this.notificationRead = false,
    this.createdAt,
    this.updatedAt,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) =>
      _$BookingModelFromJson(json);

  Map<String, dynamic> toJson() => _$BookingModelToJson(this);

  BookingEntity toEntity() => BookingEntity(
        id: id,
        userId: userId,
        roomId: roomId,
        checkInDate: checkInDate,
        checkOutDate: checkOutDate,
        numberOfNights: numberOfNights,
        numberOfGuests: numberOfGuests,
        totalPrice: totalPrice,
        status: status,
        specialRequests: specialRequests,
        cancellationReason: cancellationReason,
        paymentId: paymentId,
        paymentStatus: paymentStatus,
        refundAmount: refundAmount,
        refundReceiptUrl: refundReceiptUrl,
        refundStatus: refundStatus,
        appliedRefundPercentage: appliedRefundPercentage,
        estimatedRefundAmount: estimatedRefundAmount,
        cancellationDeniedReason: cancellationDeniedReason,
        cancellationRequestedAt: cancellationRequestedAt,
        cancellationApprovedAt: cancellationApprovedAt,
        cancellationDeniedAt: cancellationDeniedAt,
        createdAt: createdAt,
        updatedAt: updatedAt,
      );

  factory BookingModel.fromEntity(BookingEntity entity) => BookingModel(
        id: entity.id,
        userId: entity.userId,
        roomId: entity.roomId,
        checkInDate: entity.checkInDate,
        checkOutDate: entity.checkOutDate,
        numberOfNights: entity.numberOfNights,
        numberOfGuests: entity.numberOfGuests,
        totalPrice: entity.totalPrice,
        status: entity.status,
        specialRequests: entity.specialRequests,
        cancellationReason: entity.cancellationReason,
        paymentId: entity.paymentId,
        paymentStatus: entity.paymentStatus,
        refundAmount: entity.refundAmount,
        refundReceiptUrl: entity.refundReceiptUrl,
        refundStatus: entity.refundStatus,
        appliedRefundPercentage: entity.appliedRefundPercentage,
        estimatedRefundAmount: entity.estimatedRefundAmount,
        cancellationDeniedReason: entity.cancellationDeniedReason,
        cancellationRequestedAt: entity.cancellationRequestedAt,
        cancellationApprovedAt: entity.cancellationApprovedAt,
        cancellationDeniedAt: entity.cancellationDeniedAt,
        notificationRead: false,
        createdAt: entity.createdAt,
        updatedAt: entity.updatedAt,
      );

  BookingModel copyWith({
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
    bool? notificationRead,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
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
      notificationRead: notificationRead ?? this.notificationRead,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}

DateTime _dateTimeFromJson(dynamic data) {
  if (data is Timestamp) {
    return data.toDate();
  } else if (data is int) {
    return DateTime.fromMillisecondsSinceEpoch(data);
  } else if (data is String) {
    return DateTime.parse(data);
  } else if (data is DateTime) {
    return data;
  }
  return DateTime.now();
}

DateTime? _dateTimeFromJsonNullable(dynamic data) {
  if (data == null) return null;
  if (data is Timestamp) {
    return data.toDate();
  } else if (data is int) {
    return DateTime.fromMillisecondsSinceEpoch(data);
  } else if (data is String) {
    return DateTime.tryParse(data) ?? DateTime.now();
  } else if (data is DateTime) {
    return data;
  }
  return null;
}

dynamic _dateTimeToJson(DateTime date) {
  return date.millisecondsSinceEpoch;
}

dynamic _dateTimeToJsonNullable(DateTime? date) {
  return date?.millisecondsSinceEpoch;
}
