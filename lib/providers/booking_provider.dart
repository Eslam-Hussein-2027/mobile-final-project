import 'package:flutter/material.dart';
import '../services/booking_repository.dart';
import '../services/event_repository.dart';
import '../models/booking_model.dart';

/// Booking provider for managing booking state
class BookingProvider extends ChangeNotifier {
  final BookingRepository _bookingRepository;
  final EventRepository _eventRepository;
  List<BookingModel> _bookings = [];
  bool _isLoading = false;
  String? _errorMessage;

  BookingProvider(this._bookingRepository, this._eventRepository);

  /// All bookings (for Admin)
  List<BookingModel> get allBookings => _bookings;

  /// Whether loading operation is in progress
  bool get isLoading => _isLoading;

  /// Last error message
  String? get errorMessage => _errorMessage;

  /// Load all bookings from Firestore
  Future<void> loadBookings() async {
    _isLoading = true;
    notifyListeners();

    _bookings = await _bookingRepository.loadBookings();

    _isLoading = false;
    notifyListeners();
  }

  /// Load bookings for a specific user
  Future<void> loadUserBookings(String userId) async {
    _isLoading = true;
    notifyListeners();

    _bookings = await _bookingRepository.loadUserBookings(userId);

    _isLoading = false;
    notifyListeners();
  }

  /// Get bookings for current user (from loaded list)
  List<BookingModel> getBookingsByUser(String userId) {
    return _bookings.where((b) => b.userId == userId).toList();
  }

  /// Get bookings for a specific event
  List<BookingModel> getBookingsByEvent(String eventId) {
    return _bookings.where((b) => b.eventId == eventId).toList();
  }

  /// Get booking by ID
  BookingModel? getBookingById(String id) {
    try {
      return _bookings.firstWhere((b) => b.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Check if a seat is taken for an event (async Firestore check)
  Future<bool> isSeatTaken(
    String eventId,
    int seatNumber, {
    String? excludeBookingId,
  }) async {
    return _bookingRepository.isSeatTaken(
      eventId,
      seatNumber,
      excludeBookingId: excludeBookingId,
    );
  }

  /// Get the next available seat for an event
  Future<int> getNextAvailableSeat(String eventId) async {
    return _bookingRepository.getNextAvailableSeat(eventId);
  }

  /// Create a new booking with auto-assigned seat and validation
  Future<bool> createBooking({
    required String eventId,
    required String eventName,
    required String userId,
    required String attendeeName,
    required String phone,
    required int ticketCount,
    required double totalAmount,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Check seat availability in event first
      final event = await _eventRepository.getEventById(eventId);
      if (event == null) {
        throw Exception('Event not found');
      }

      if (event.isSoldOut) {
        throw Exception('Sorry, this event is sold out!');
      }

      if (event.availableSeats < ticketCount) {
        throw Exception(
          'Not enough seats available. Only ${event.availableSeats} seats left.',
        );
      }

      // Auto-assign the next available seat number
      final seatNumber = await _bookingRepository.getNextAvailableSeat(eventId);

      final booking = BookingModel(
        id: '', // Will be set by Firestore
        eventId: eventId,
        eventName: eventName,
        userId: userId,
        attendeeName: attendeeName,
        phone: phone,
        seatNumber: seatNumber,
        ticketCount: ticketCount,
        totalAmount: totalAmount,
        status: 'confirmed',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Create booking first
      await _bookingRepository.createBooking(booking);

      // Then decrease available seats
      await _eventRepository.decreaseAvailableSeats(eventId, ticketCount);

      // Reload bookings
      _bookings = await _bookingRepository.loadBookings();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Update an existing booking
  Future<bool> updateBooking(BookingModel booking) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await _bookingRepository.updateBooking(booking);

      // Reload bookings
      _bookings = await _bookingRepository.loadBookings();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _errorMessage = e.toString().replaceAll('Exception: ', '');
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete a booking
  Future<bool> deleteBooking(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _bookingRepository.deleteBooking(id);
      _bookings = await _bookingRepository.loadBookings();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Cancel a booking (changes status instead of deleting)
  Future<bool> cancelBooking(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _bookingRepository.cancelBooking(id);
      _bookings = await _bookingRepository.loadBookings();
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
