/// Application-wide constants for the Event Ticketing System
library;

import 'package:flutter/material.dart';

/// SharedPreferences keys for local storage
class PrefsKeys {
  static const String isLoggedIn = 'isLoggedIn';
  static const String userJson = 'userJson';
  static const String themeMode = 'themeMode';
  static const String eventsJson = 'eventsJson';
  static const String bookingsJson = 'bookingsJson';

  PrefsKeys._();
}

/// Admin emails - these users will be assigned admin role
class AdminEmails {
  /// List of emails that should have admin privileges
  static const List<String> adminList = [
    'admin@demo.com',
    // Add more admin emails here
  ];

  /// Check if an email has admin role
  static bool isAdmin(String email) => adminList.contains(email.toLowerCase());

  AdminEmails._();
}

/// User roles
class UserRole {
  static const String admin = 'admin';
  static const String user = 'user';

  UserRole._();
}

/// Booking status options
class BookingStatus {
  static const String confirmed = 'confirmed';
  static const String pending = 'pending';
  static const String cancelled = 'cancelled';

  static List<String> get all => [confirmed, pending, cancelled];

  BookingStatus._();
}

/// Event categories
class EventCategories {
  static const List<String> all = [
    'Music',
    'Clothing',
    'Festival',
    'Sports',
    'Tech',
    'Art',
    'Food',
    'Business',
  ];

  EventCategories._();
}

/// App-wide UI constants
class AppConstants {
  static const String appName = 'Event Ticketing System';
  static const String defaultLocation = 'New York, USA';
  static const String placeholderImage = 'assets/images/event_placeholder.png';

  // Colors
  static const Color primaryColor = Color(0xFF6750A4);
  static const Color secondaryColor = Color(0xFF625B71);
  static const Color tertiaryColor = Color(0xFF7D5260);

  AppConstants._();
}
