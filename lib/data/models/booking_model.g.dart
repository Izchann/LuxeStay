// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'booking_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

BookingModel _$BookingModelFromJson(Map<String, dynamic> json) => BookingModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      roomId: json['roomId'] as String,
      checkInDate: _dateTimeFromJson(json['checkInDate']),
      checkOutDate: _dateTimeFromJson(json['checkOutDate']),
      numberOfNights: (json['numberOfNights'] as num).toInt(),
      numberOfGuests: (json['numberOfGuests'] as num).toInt(),
      totalPrice: (json['totalPrice'] as num).toDouble(),
      status: json['status'] as String,
      specialRequests: json['specialRequests'] as String?,
      cancellationReason: json['cancellationReason'] as String?,
      paymentId: json['paymentId'] as String?,
      paymentStatus: json['paymentStatus'] as String?,
      refundAmount: (json['refundAmount'] as num?)?.toDouble(),
      refundReceiptUrl: json['refundReceiptUrl'] as String?,
      refundStatus: json['refundStatus'] as String?,
      appliedRefundPercentage:
          (json['appliedRefundPercentage'] as num?)?.toDouble(),
      estimatedRefundAmount:
          (json['estimatedRefundAmount'] as num?)?.toDouble(),
      cancellationDeniedReason: json['cancellationDeniedReason'] as String?,
      cancellationRequestedAt:
          _dateTimeFromJsonNullable(json['cancellationRequestedAt']),
      cancellationApprovedAt:
          _dateTimeFromJsonNullable(json['cancellationApprovedAt']),
      cancellationDeniedAt:
          _dateTimeFromJsonNullable(json['cancellationDeniedAt']),
      notificationRead: json['notificationRead'] as bool? ?? false,
      createdAt: _dateTimeFromJsonNullable(json['createdAt']),
      updatedAt: _dateTimeFromJsonNullable(json['updatedAt']),
    );

Map<String, dynamic> _$BookingModelToJson(BookingModel instance) =>
    <String, dynamic>{
      'id': instance.id,
      'userId': instance.userId,
      'roomId': instance.roomId,
      'checkInDate': _dateTimeToJson(instance.checkInDate),
      'checkOutDate': _dateTimeToJson(instance.checkOutDate),
      'numberOfNights': instance.numberOfNights,
      'numberOfGuests': instance.numberOfGuests,
      'totalPrice': instance.totalPrice,
      'status': instance.status,
      'specialRequests': instance.specialRequests,
      'cancellationReason': instance.cancellationReason,
      'paymentId': instance.paymentId,
      'paymentStatus': instance.paymentStatus,
      'refundAmount': instance.refundAmount,
      'refundReceiptUrl': instance.refundReceiptUrl,
      'refundStatus': instance.refundStatus,
      'appliedRefundPercentage': instance.appliedRefundPercentage,
      'estimatedRefundAmount': instance.estimatedRefundAmount,
      'cancellationDeniedReason': instance.cancellationDeniedReason,
      'cancellationRequestedAt':
          _dateTimeToJsonNullable(instance.cancellationRequestedAt),
      'cancellationApprovedAt':
          _dateTimeToJsonNullable(instance.cancellationApprovedAt),
      'cancellationDeniedAt':
          _dateTimeToJsonNullable(instance.cancellationDeniedAt),
      'notificationRead': instance.notificationRead,
      'createdAt': _dateTimeToJsonNullable(instance.createdAt),
      'updatedAt': _dateTimeToJsonNullable(instance.updatedAt),
    };
