/// Booking model representing event ticket bookings
class BookingModel {
  final String id;
  final String eventId;
  final String eventName;
  final String userId;
  final String attendeeName;
  final String phone;
  final int seatNumber;
  final int ticketCount;
  final double totalAmount;
  final String status;
  final DateTime createdAt;
  final DateTime updatedAt;

  const BookingModel({
    required this.id,
    required this.eventId,
    required this.eventName,
    required this.userId,
    required this.attendeeName,
    required this.phone,
    required this.seatNumber,
    required this.ticketCount,
    required this.totalAmount,
    required this.status,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a copy with updated fields
  BookingModel copyWith({
    String? id,
    String? eventId,
    String? eventName,
    String? userId,
    String? attendeeName,
    String? phone,
    int? seatNumber,
    int? ticketCount,
    double? totalAmount,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return BookingModel(
      id: id ?? this.id,
      eventId: eventId ?? this.eventId,
      eventName: eventName ?? this.eventName,
      userId: userId ?? this.userId,
      attendeeName: attendeeName ?? this.attendeeName,
      phone: phone ?? this.phone,
      seatNumber: seatNumber ?? this.seatNumber,
      ticketCount: ticketCount ?? this.ticketCount,
      totalAmount: totalAmount ?? this.totalAmount,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Create from JSON map
  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id'] as String,
      eventId: json['eventId'] as String,
      eventName: json['eventName'] as String,
      userId: json['userId'] as String,
      attendeeName: json['attendeeName'] as String,
      phone: json['phone'] as String,
      seatNumber: json['seatNumber'] as int,
      ticketCount: json['ticketCount'] as int,
      totalAmount: (json['totalAmount'] as num).toDouble(),
      status: json['status'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'eventId': eventId,
      'eventName': eventName,
      'userId': userId,
      'attendeeName': attendeeName,
      'phone': phone,
      'seatNumber': seatNumber,
      'ticketCount': ticketCount,
      'totalAmount': totalAmount,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Check if booking is confirmed
  bool get isConfirmed => status == 'confirmed';

  /// Check if booking is pending
  bool get isPending => status == 'pending';

  /// Check if booking is cancelled
  bool get isCancelled => status == 'cancelled';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BookingModel &&
          runtimeType == other.runtimeType &&
          id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'BookingModel{id: $id, eventId: $eventId, seatNumber: $seatNumber, status: $status}';
  }
}
