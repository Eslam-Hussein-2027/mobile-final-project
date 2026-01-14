/// Event model representing ticketed events
class EventModel {
  final String id;
  final String name;
  final String location;
  final String category;
  final DateTime date;
  final String time;
  final double price;
  final String details;
  final String? posterPathOrUrl;
  final int totalSeats;
  final int availableSeats;
  final DateTime createdAt;
  final DateTime updatedAt;

  const EventModel({
    required this.id,
    required this.name,
    required this.location,
    required this.category,
    required this.date,
    required this.time,
    required this.price,
    required this.details,
    this.posterPathOrUrl,
    required this.totalSeats,
    required this.availableSeats,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Create a copy with updated fields
  EventModel copyWith({
    String? id,
    String? name,
    String? location,
    String? category,
    DateTime? date,
    String? time,
    double? price,
    String? details,
    String? posterPathOrUrl,
    int? totalSeats,
    int? availableSeats,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return EventModel(
      id: id ?? this.id,
      name: name ?? this.name,
      location: location ?? this.location,
      category: category ?? this.category,
      date: date ?? this.date,
      time: time ?? this.time,
      price: price ?? this.price,
      details: details ?? this.details,
      posterPathOrUrl: posterPathOrUrl ?? this.posterPathOrUrl,
      totalSeats: totalSeats ?? this.totalSeats,
      availableSeats: availableSeats ?? this.availableSeats,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Create from JSON map
  factory EventModel.fromJson(Map<String, dynamic> json) {
    return EventModel(
      id: json['id'] as String,
      name: json['name'] as String,
      location: json['location'] as String,
      category: json['category'] as String,
      date: DateTime.parse(json['date'] as String),
      time: json['time'] as String,
      price: (json['price'] as num).toDouble(),
      details: json['details'] as String,
      posterPathOrUrl: json['posterPathOrUrl'] as String?,
      totalSeats: json['totalSeats'] as int? ?? 100,
      availableSeats: json['availableSeats'] as int? ?? 100,
      createdAt: DateTime.parse(json['createdAt'] as String),
      updatedAt: DateTime.parse(json['updatedAt'] as String),
    );
  }

  /// Convert to JSON map
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'location': location,
      'category': category,
      'date': date.toIso8601String(),
      'time': time,
      'price': price,
      'details': details,
      'posterPathOrUrl': posterPathOrUrl,
      'totalSeats': totalSeats,
      'availableSeats': availableSeats,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  /// Check if event is upcoming
  bool get isUpcoming => date.isAfter(DateTime.now());

  /// Check if event is today
  bool get isToday {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  /// Check if event is sold out
  bool get isSoldOut => availableSeats <= 0;

  /// Get percentage of seats sold
  double get seatsSoldPercentage =>
      totalSeats > 0 ? ((totalSeats - availableSeats) / totalSeats) * 100 : 0;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is EventModel && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'EventModel{id: $id, name: $name, category: $category, seats: $availableSeats/$totalSeats}';
  }
}
