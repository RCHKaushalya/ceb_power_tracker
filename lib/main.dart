import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/schedule_provider.dart';
import 'services/notification_service.dart';
import 'screens/home_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  // Required before any async work in main()
  WidgetsFlutterBinding.ensureInitialized();

  // Set up notifications
  await NotificationService.initialize();

  runApp(const CebTrackerApp());
}

class CebTrackerApp extends StatelessWidget {
  const CebTrackerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      // Create the provider once — available to all screens
      create: (_) => ScheduleProvider()..initialize(),
      child: MaterialApp(
        title: 'CEB Power Tracker',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1B5E20), // Deep green — Sri Lanka flag
            brightness: Brightness.light,
          ),
          useMaterial3: true,
        ),
        darkTheme: ThemeData(
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1B5E20),
            brightness: Brightness.dark,
          ),
          useMaterial3: true,
        ),
        themeMode: ThemeMode.system, // Respect system dark/light mode
        home: const HomeScreen(),
        routes: {'/settings': (_) => const SettingsScreen()},
      ),
    );
  }
}
