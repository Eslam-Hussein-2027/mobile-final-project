import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'helpers/app_theme.dart';
import 'providers/theme_provider.dart';
import 'screens/auth_screens/splash_screen.dart';

/// Main application widget with theme configuration
class EventTicketApp extends StatelessWidget {
  const EventTicketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, _) {
        return MaterialApp(
          title: 'Event Ticketing System',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.themeMode,
          home: const SplashScreen(),
        );
      },
    );
  }
}
