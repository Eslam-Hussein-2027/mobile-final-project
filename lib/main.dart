import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' hide AuthProvider;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'firebase_options.dart';
import 'services/prefs_service.dart';
import 'services/auth_repository.dart';
import 'services/event_repository.dart';
import 'services/booking_repository.dart';
import 'providers/theme_provider.dart';
import 'providers/auth_provider.dart';
import 'providers/event_provider.dart';
import 'providers/booking_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  FirebaseAuth.instance.setSettings(appVerificationDisabledForTesting: true);

  final prefs = await SharedPreferences.getInstance();
  final prefsService = PrefsService(prefs);

  final authRepository = AuthRepository(prefsService);
  final eventRepository = EventRepository();
  final bookingRepository = BookingRepository();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(prefsService)..loadTheme(),
        ),
        ChangeNotifierProvider(create: (_) => AuthProvider(authRepository)),
        ChangeNotifierProvider(create: (_) => EventProvider(eventRepository)),
        ChangeNotifierProvider(
          create: (_) => BookingProvider(bookingRepository, eventRepository),
        ),
      ],
      child: const EventTicketApp(),
    ),
  );
}
