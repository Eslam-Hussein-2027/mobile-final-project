import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../helpers/consts.dart';
import '../models/user_model.dart';
import '../models/event_model.dart';
import '../models/booking_model.dart';

/// SharedPreferences wrapper for local data persistence
class PrefsService {
  final SharedPreferences _prefs;

  PrefsService(this._prefs);

  // ============ Authentication ============

  /// Save login state
  Future<void> setLoggedIn(bool value) async {
    await _prefs.setBool(PrefsKeys.isLoggedIn, value);
  }

  /// Check if user is logged in
  bool isLoggedIn() {
    return _prefs.getBool(PrefsKeys.isLoggedIn) ?? false;
  }

  /// Save current user
  Future<void> saveUser(UserModel user) async {
    final json = jsonEncode(user.toJson());
    await _prefs.setString(PrefsKeys.userJson, json);
  }

  /// Load current user
  UserModel? loadUser() {
    final json = _prefs.getString(PrefsKeys.userJson);
    if (json == null) return null;
    return UserModel.fromJson(jsonDecode(json));
  }

  /// Clear user data
  Future<void> clearUser() async {
    await _prefs.remove(PrefsKeys.userJson);
    await _prefs.remove(PrefsKeys.isLoggedIn);
  }

  // ============ Theme ============

  /// Save theme mode (true = dark, false = light)
  Future<void> saveTheme(bool isDark) async {
    await _prefs.setBool(PrefsKeys.themeMode, isDark);
  }

  /// Load theme mode
  bool loadTheme() {
    return _prefs.getBool(PrefsKeys.themeMode) ?? false;
  }

  // ============ Events ============

  /// Save events list
  Future<void> saveEvents(List<EventModel> events) async {
    final jsonList = events.map((e) => e.toJson()).toList();
    await _prefs.setString(PrefsKeys.eventsJson, jsonEncode(jsonList));
  }

  /// Load events list
  List<EventModel> loadEvents() {
    final json = _prefs.getString(PrefsKeys.eventsJson);
    if (json == null) return [];
    final List<dynamic> jsonList = jsonDecode(json);
    return jsonList.map((e) => EventModel.fromJson(e)).toList();
  }

  // ============ Bookings ============

  /// Save bookings list
  Future<void> saveBookings(List<BookingModel> bookings) async {
    final jsonList = bookings.map((b) => b.toJson()).toList();
    await _prefs.setString(PrefsKeys.bookingsJson, jsonEncode(jsonList));
  }

  /// Load bookings list
  List<BookingModel> loadBookings() {
    final json = _prefs.getString(PrefsKeys.bookingsJson);
    if (json == null) return [];
    final List<dynamic> jsonList = jsonDecode(json);
    return jsonList.map((b) => BookingModel.fromJson(b)).toList();
  }

  // ============ Clear All ============

  /// Clear all app data
  Future<void> clearAll() async {
    await _prefs.clear();
  }
}
