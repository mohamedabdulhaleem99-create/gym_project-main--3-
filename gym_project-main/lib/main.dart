import 'package:flutter/material.dart';

import 'screens/welcome_screen.dart';
import 'theme/theme_notifier.dart';
import 'camera_screen.dart';
import 'compare_screen.dart';
import 'photo_db.dart';
import 'progress_photo_screen.dart';

// Flutter starts here and hands control to the root application widget.
void main() {
  runApp(const GymRoutineApp());
}

class GymRoutineApp extends StatelessWidget {
  const GymRoutineApp({super.key});

  Route<dynamic>? _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/progress-photos':
        return MaterialPageRoute<void>(
          builder: (_) => const ProgressPhotoScreen(),
          settings: settings,
        );
      case '/camera':
        return MaterialPageRoute<void>(
          builder: (_) => const CameraScreen(),
          settings: settings,
        );
      case '/compare':
        final arguments = settings.arguments;
        if (arguments is Map<String, ProgressPhoto>) {
          final before = arguments['before'];
          final after = arguments['after'];
          if (before != null && after != null) {
            return MaterialPageRoute<void>(
              builder: (_) => CompareScreen(before: before, after: after),
              settings: settings,
            );
          }
        }
        return MaterialPageRoute<void>(
          builder: (_) => const Scaffold(
            body: Center(child: Text('Missing photos for comparison.')),
          ),
          settings: settings,
        );
      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuild MaterialApp whenever a theme toggle changes the shared notifier.
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: 'LiftIQ',
          themeMode: currentMode,
          theme: ThemeData(
            brightness: Brightness.light,
            scaffoldBackgroundColor: const Color(0xFFF4F5F9),
            primaryColor: Colors.deepPurple,
            colorScheme: const ColorScheme.light(
              primary: Colors.deepPurple,
              surface: Colors.white,
              secondary: Colors.amber,
            ),
            cardTheme: CardThemeData(
              color: Colors.white,
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            useMaterial3: true,
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF0F0F12),
            primaryColor: Colors.deepPurpleAccent,
            colorScheme: const ColorScheme.dark(
              primary: Colors.deepPurpleAccent,
              surface: Color(0xFF1E1E24),
              secondary: Colors.amberAccent,
            ),
            cardTheme: CardThemeData(
              color: const Color(0xFF1E1E24),
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            useMaterial3: true,
          ),
          home: const WelcomeScreen(),
          onGenerateRoute: _onGenerateRoute,
        );
      },
    );
  }
}
