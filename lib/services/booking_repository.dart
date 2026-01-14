import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/booking_model.dart';
import 'firebase_service.dart';

/// Booking repository using Cloud Firestore with seat uniqueness enforcement
class BookingRepository {
  /// Load all bookings from Firestore
  Future<List<BookingModel>> loadBookings() async {
    try {
      final snapshot = await FirebaseService.bookingsCollection
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => _docToBooking(doc)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get bookings for a specific user
  Future<List<BookingModel>> loadUserBookings(String userId) async {
    try {
      final snapshot = await FirebaseService.bookingsCollection
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map((doc) => _docToBooking(doc)).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get bookings stream for real-time updates
  Stream<List<BookingModel>> bookingsStream(String userId) {
    return FirebaseService.bookingsCollection
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) => _docToBooking(doc)).toList(),
        );
  }

  /// Check if a seat is taken for a specific event
  Future<bool> isSeatTaken(
    String eventId,
    int seatNumber, {
    String? excludeBookingId,
  }) async {
    try {
      var query = FirebaseService.bookingsCollection
          .where('eventId', isEqualTo: eventId)
          .where('seatNumber', isEqualTo: seatNumber)
          .where('status', isNotEqualTo: 'cancelled');

      final snapshot = await query.get();

      if (excludeBookingId != null) {
        // Exclude current booking when updating
        return snapshot.docs.any((doc) => doc.id != excludeBookingId);
      }

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get the next available seat number for an event (starting from 1)
  Future<int> getNextAvailableSeat(String eventId) async {
    try {
      // Get all booked seats for this event
      final snapshot = await FirebaseService.bookingsCollection
          .where('eventId', isEqualTo: eventId)
          .where('status', isNotEqualTo: 'cancelled')
          .get();

      // Extract all taken seat numbers
      final takenSeats = snapshot.docs
          .map((doc) => doc.data()['seatNumber'] as int)
          .toSet();

      // Find the first available seat starting from 1
      int seatNumber = 1;
      while (takenSeats.contains(seatNumber)) {
        seatNumber++;
      }

      return seatNumber;
    } catch (e) {
      return 1; // Default to seat 1 if error
    }
  }

  /// Create a new booking with seat uniqueness check
  Future<BookingModel?> createBooking(BookingModel booking) async {
    // Check seat availability first
    final seatTaken = await isSeatTaken(booking.eventId, booking.seatNumber);
    if (seatTaken) {
      throw Exception(
        'Seat ${booking.seatNumber} is already booked for this event',
      );
    }

    final docRef = await FirebaseService.bookingsCollection.add({
      'eventId': booking.eventId,
      'eventName': booking.eventName,
      'userId': booking.userId,
      'attendeeName': booking.attendeeName,
      'phone': booking.phone,
      'seatNumber': booking.seatNumber,
      'ticketCount': booking.ticketCount,
      'totalAmount': booking.totalAmount,
      'status': booking.status,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return booking.copyWith(id: docRef.id);
  }

  /// Update an existing booking with seat uniqueness check
  Future<bool> updateBooking(BookingModel booking) async {
    // Check seat availability (excluding current booking)
    final seatTaken = await isSeatTaken(
      booking.eventId,
      booking.seatNumber,
      excludeBookingId: booking.id,
    );
    if (seatTaken) {
      throw Exception(
        'Seat ${booking.seatNumber} is already booked for this event',
      );
    }

    await FirebaseService.bookingDoc(booking.id).update({
      'attendeeName': booking.attendeeName,
      'phone': booking.phone,
      'seatNumber': booking.seatNumber,
      'ticketCount': booking.ticketCount,
      'totalAmount': booking.totalAmount,
      'status': booking.status,
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return true;
  }

  /// Delete a booking
  Future<void> deleteBooking(String bookingId) async {
    await FirebaseService.bookingDoc(bookingId).delete();
  }

  /// Cancel a booking (update status)
  Future<void> cancelBooking(String bookingId) async {
    await FirebaseService.bookingDoc(bookingId).update({
      'status': 'cancelled',
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Get booking by ID
  Future<BookingModel?> getBookingById(String bookingId) async {
    try {
      final doc = await FirebaseService.bookingDoc(bookingId).get();
      if (!doc.exists) return null;
      return _docToBooking(doc);
    } catch (e) {
      return null;
    }
  }

  /// Convert Firestore document to BookingModel
  BookingModel _docToBooking(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return BookingModel(
      id: doc.id,
      eventId: data['eventId'] ?? '',
      eventName: data['eventName'] ?? '',
      userId: data['userId'] ?? '',
      attendeeName: data['attendeeName'] ?? '',
      phone: data['phone'] ?? '',
      seatNumber: data['seatNumber'] ?? 0,
      ticketCount: data['ticketCount'] ?? 1,
      totalAmount: (data['totalAmount'] as num).toDouble(),
      status: data['status'] ?? 'pending',
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }
}
