import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/event_model.dart';
import 'firebase_service.dart';

/// Event repository using Cloud Firestore
class EventRepository {
  /// Helper to parse event from Firestore document
  EventModel _parseEvent(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data()!;
    return EventModel(
      id: doc.id,
      name: data['name'] ?? '',
      location: data['location'] ?? '',
      category: data['category'] ?? '',
      date: (data['date'] as Timestamp).toDate(),
      time: data['time'] ?? '',
      price: (data['price'] as num).toDouble(),
      details: data['details'] ?? '',
      posterPathOrUrl: data['posterPathOrUrl'],
      totalSeats: data['totalSeats'] as int? ?? 100,
      availableSeats: data['availableSeats'] as int? ?? 100,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  /// Load all events from Firestore
  Future<List<EventModel>> loadEvents() async {
    try {
      final snapshot = await FirebaseService.eventsCollection
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map(_parseEvent).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get events stream for real-time updates
  Stream<List<EventModel>> get eventsStream {
    return FirebaseService.eventsCollection
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map(_parseEvent).toList());
  }

  /// Add a new event to Firestore
  Future<EventModel> addEvent(EventModel event) async {
    final docRef = await FirebaseService.eventsCollection.add({
      'name': event.name,
      'location': event.location,
      'category': event.category,
      'date': Timestamp.fromDate(event.date),
      'time': event.time,
      'price': event.price,
      'details': event.details,
      'posterPathOrUrl': event.posterPathOrUrl,
      'totalSeats': event.totalSeats,
      'availableSeats': event.availableSeats,
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return event.copyWith(id: docRef.id);
  }

  /// Update an existing event
  Future<void> updateEvent(EventModel event) async {
    await FirebaseService.eventDoc(event.id).update({
      'name': event.name,
      'location': event.location,
      'category': event.category,
      'date': Timestamp.fromDate(event.date),
      'time': event.time,
      'price': event.price,
      'details': event.details,
      'posterPathOrUrl': event.posterPathOrUrl,
      'totalSeats': event.totalSeats,
      'availableSeats': event.availableSeats,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  /// Delete an event
  Future<void> deleteEvent(String eventId) async {
    await FirebaseService.eventDoc(eventId).delete();
  }

  /// Get event by ID
  Future<EventModel?> getEventById(String eventId) async {
    try {
      final doc = await FirebaseService.eventDoc(eventId).get();
      if (!doc.exists) return null;
      return _parseEvent(doc);
    } catch (e) {
      return null;
    }
  }

  /// Decrease available seats when booking
  Future<bool> decreaseAvailableSeats(String eventId, int ticketCount) async {
    try {
      return await FirebaseFirestore.instance.runTransaction((
        transaction,
      ) async {
        final eventDoc = FirebaseService.eventDoc(eventId);
        final snapshot = await transaction.get(eventDoc);

        if (!snapshot.exists) {
          throw Exception('Event not found');
        }

        final currentAvailable =
            snapshot.data()!['availableSeats'] as int? ?? 0;

        if (currentAvailable < ticketCount) {
          throw Exception('Not enough seats available');
        }

        transaction.update(eventDoc, {
          'availableSeats': currentAvailable - ticketCount,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        return true;
      });
    } catch (e) {
      return false;
    }
  }

  /// Increase available seats when canceling booking
  Future<bool> increaseAvailableSeats(String eventId, int ticketCount) async {
    try {
      return await FirebaseFirestore.instance.runTransaction((
        transaction,
      ) async {
        final eventDoc = FirebaseService.eventDoc(eventId);
        final snapshot = await transaction.get(eventDoc);

        if (!snapshot.exists) return false;

        final currentAvailable =
            snapshot.data()!['availableSeats'] as int? ?? 0;
        final totalSeats = snapshot.data()!['totalSeats'] as int? ?? 100;

        // Don't exceed total seats
        final newAvailable = (currentAvailable + ticketCount).clamp(
          0,
          totalSeats,
        );

        transaction.update(eventDoc, {
          'availableSeats': newAvailable,
          'updatedAt': FieldValue.serverTimestamp(),
        });

        return true;
      });
    } catch (e) {
      return false;
    }
  }

  /// Search events by name
  Future<List<EventModel>> searchEvents(String query) async {
    final events = await loadEvents();
    final lowerQuery = query.toLowerCase();
    return events.where((event) {
      return event.name.toLowerCase().contains(lowerQuery) ||
          event.location.toLowerCase().contains(lowerQuery) ||
          event.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Filter events by category
  Future<List<EventModel>> filterByCategory(String category) async {
    try {
      final snapshot = await FirebaseService.eventsCollection
          .where('category', isEqualTo: category)
          .orderBy('createdAt', descending: true)
          .get();

      return snapshot.docs.map(_parseEvent).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get available events (with seats)
  Future<List<EventModel>> getAvailableEvents() async {
    final events = await loadEvents();
    return events
        .where((event) => !event.isSoldOut && event.isUpcoming)
        .toList();
  }
}
