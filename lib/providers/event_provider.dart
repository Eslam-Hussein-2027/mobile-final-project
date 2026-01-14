import 'package:flutter/material.dart';
import '../services/event_repository.dart';
import '../models/event_model.dart';

/// Event provider for managing event state
class EventProvider extends ChangeNotifier {
  final EventRepository _eventRepository;
  List<EventModel> _events = [];
  List<EventModel> _filteredEvents = [];
  String _searchQuery = '';
  String? _selectedCategory;
  bool _isLoading = false;

  EventProvider(this._eventRepository);

  /// All events
  List<EventModel> get events => _events;

  /// Filtered events based on search and category
  List<EventModel> get filteredEvents => _filteredEvents;

  /// Upcoming events only
  List<EventModel> get upcomingEvents =>
      _events.where((e) => e.isUpcoming).toList();

  /// Current search query
  String get searchQuery => _searchQuery;

  /// Selected category filter
  String? get selectedCategory => _selectedCategory;

  /// Whether loading operation is in progress
  bool get isLoading => _isLoading;

  /// Load all events from Firestore
  Future<void> loadEvents() async {
    _isLoading = true;
    notifyListeners();

    _events = await _eventRepository.loadEvents();
    _applyFilters();

    _isLoading = false;
    notifyListeners();
  }

  /// Get event by ID
  Future<EventModel?> getEventById(String id) async {
    return _eventRepository.getEventById(id);
  }

  /// Search events
  void search(String query) {
    _searchQuery = query;
    _applyFilters();
    notifyListeners();
  }

  /// Filter by category
  void filterByCategory(String? category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  /// Clear all filters
  void clearFilters() {
    _searchQuery = '';
    _selectedCategory = null;
    _applyFilters();
    notifyListeners();
  }

  /// Apply current filters to event list
  void _applyFilters() {
    var result = List<EventModel>.from(_events);

    // Apply search
    if (_searchQuery.isNotEmpty) {
      final query = _searchQuery.toLowerCase();
      result = result.where((e) {
        return e.name.toLowerCase().contains(query) ||
            e.location.toLowerCase().contains(query) ||
            e.category.toLowerCase().contains(query);
      }).toList();
    }

    // Apply category filter
    if (_selectedCategory != null) {
      result = result.where((e) => e.category == _selectedCategory).toList();
    }

    _filteredEvents = result;
  }

  /// Add a new event (Admin only)
  Future<EventModel> addEvent({
    required String name,
    required String location,
    required String category,
    required DateTime date,
    required String time,
    required double price,
    required String details,
    required int totalSeats,
    String? posterPathOrUrl,
  }) async {
    _isLoading = true;
    notifyListeners();

    final event = EventModel(
      id: '', // Will be set by Firestore
      name: name,
      location: location,
      category: category,
      date: date,
      time: time,
      price: price,
      details: details,
      posterPathOrUrl: posterPathOrUrl,
      totalSeats: totalSeats,
      availableSeats: totalSeats, // Initially all seats are available
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );

    final newEvent = await _eventRepository.addEvent(event);

    // Reload events from Firestore
    await loadEvents();

    return newEvent;
  }

  /// Update an existing event (Admin only)
  Future<bool> updateEvent(EventModel event) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _eventRepository.updateEvent(event);
      await loadEvents();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  /// Delete an event (Admin only)
  Future<bool> deleteEvent(String id) async {
    _isLoading = true;
    notifyListeners();

    try {
      await _eventRepository.deleteEvent(id);
      await loadEvents();
      return true;
    } catch (e) {
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }
}
