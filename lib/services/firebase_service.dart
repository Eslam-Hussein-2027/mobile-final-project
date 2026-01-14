import 'package:cloud_firestore/cloud_firestore.dart';

/// Firebase Firestore service for collection references
class FirebaseService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Users collection reference
  static CollectionReference<Map<String, dynamic>> get usersCollection =>
      _firestore.collection('users');

  /// Events collection reference
  static CollectionReference<Map<String, dynamic>> get eventsCollection =>
      _firestore.collection('events');

  /// Bookings collection reference
  static CollectionReference<Map<String, dynamic>> get bookingsCollection =>
      _firestore.collection('bookings');

  /// Get a user document by ID
  static DocumentReference<Map<String, dynamic>> userDoc(String userId) =>
      usersCollection.doc(userId);

  /// Get an event document by ID
  static DocumentReference<Map<String, dynamic>> eventDoc(String eventId) =>
      eventsCollection.doc(eventId);

  /// Get a booking document by ID
  static DocumentReference<Map<String, dynamic>> bookingDoc(String bookingId) =>
      bookingsCollection.doc(bookingId);
}
