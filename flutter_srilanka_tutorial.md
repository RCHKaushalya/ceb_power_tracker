# 🇱🇰 Flutter Android Development Tutorial
## Building a Real Solution for a Real Sri Lankan Problem

> **Your Mentor Says:** "Every great app was once just an idea triggered by frustration. Today, yours begins."

---

## 📌 The Problem We're Solving

### Sri Lanka's Power Cut Crisis — *An App to the Rescue*

**The Real Problem:** Sri Lanka has faced rotating power cuts (*load shedding*) for years. The Ceylon Electricity Board (CEB) and Lanka Electricity Company (LECO) announce schedules — but they're scattered across PDFs, social media posts, and phone calls. Ordinary people, especially elders, students studying at night, and small business owners, are caught off guard constantly.

**Your CS Solution:** A **Power Cut Schedule Tracker App** — a Flutter Android app that:
- Lets users enter their area/district
- Shows today's and tomorrow's load-shedding schedule
- Sends a **local notification** 15 minutes before a power cut
- Works **offline** after first load (cached data)
- Is **free to build and deploy**

**Why this matters:** This is a hyper-local problem. No major tech company is solving this well for Sri Lanka. As a CS student, *you* can.

---

## 🗺️ What You'll Build — App Overview

```
📱 CEB Power Tracker App
├── 🏠 Home Screen       → Today's schedule for selected area
├── 📅 Schedule Screen   → Weekly power cut times
├── 🔔 Notification      → Alert 15 min before power cut
├── ⚙️ Settings Screen   → Select district/area
└── 💾 Offline Cache     → Works without internet after first load
```

**Tech Stack (All Free):**
| Layer | Tool | Cost |
|---|---|---|
| Frontend | Flutter (Dart) | Free |
| Backend/API | Public CEB data + Free JSON API on Render.com | Free |
| Notifications | flutter_local_notifications | Free |
| Local Storage | shared_preferences | Free |
| State Management | Provider | Free |
| HTTP Calls | http package | Free |

---

## 🧱 PHASE 1 — Setting Up Your Environment

> **Mentor's Note:** *"A bad setup will haunt you for weeks. Do this carefully, once."*

---

### Step 1.1 — Install Flutter SDK

**Flutter** is Google's UI toolkit for building cross-platform apps using the **Dart** programming language.

1. Go to [flutter.dev/docs/get-started/install](https://flutter.dev/docs/get-started/install)
2. Choose **Windows** (or Linux/Mac depending on your machine)
3. Download the Flutter SDK zip file
4. Extract it to a safe folder:
   ```
   C:\flutter      ← Windows
   ~/flutter       ← Linux/Mac
   ```
5. Add Flutter to your **PATH** environment variable:
   - Windows: Search "Edit environment variables" → System Variables → Path → Add `C:\flutter\bin`
   - Linux/Mac: Add this to `~/.bashrc` or `~/.zshrc`:
     ```bash
     export PATH="$PATH:$HOME/flutter/bin"
     ```

6. Restart your terminal, then verify:
   ```bash
   flutter --version
   ```
   You should see something like: `Flutter 3.x.x • channel stable`

---

### Step 1.2 — Install Android Studio (Free)

Flutter builds Android apps using Android Studio's tools.

1. Download from [developer.android.com/studio](https://developer.android.com/studio) — it's **free**
2. Install it and open it
3. Go to **SDK Manager** → Install:
   - Android SDK Platform 33 (or latest)
   - Android SDK Build-Tools
   - Android Emulator
4. Create a **Virtual Device** (AVD):
   - Tools → Device Manager → Create Device
   - Choose "Pixel 6" → Select Android 13 image → Finish

---

### Step 1.3 — Install VS Code + Extensions (Free)

We'll write code in **VS Code** — it's lighter than Android Studio for coding.

1. Download VS Code from [code.visualstudio.com](https://code.visualstudio.com) — **free**
2. Install these extensions inside VS Code:
   - **Flutter** (by Dart Code)
   - **Dart** (by Dart Code)
   - **Error Lens** (shows errors inline)

---

### Step 1.4 — Run Flutter Doctor

This is Flutter's self-diagnostic tool. Run it in your terminal:

```bash
flutter doctor
```

**Expected output (all checkmarks ✓):**
```
[✓] Flutter (Channel stable, 3.x.x)
[✓] Android toolchain - develop for Android devices
[✓] Android Studio (version 2023.x)
[✓] VS Code (version 1.x)
[✓] Connected device (1 available)
```

> **Mentor's Note:** *"If you see [✗] errors, don't panic. Read the message carefully. Most issues are about accepting Android licenses. Run: `flutter doctor --android-licenses` and type 'y' to all."*

---

## 🏗️ PHASE 2 — Understanding the Project Structure

> **Mentor's Note:** *"Most beginners skip this. Don't. Understanding structure is understanding the language."*

---

### Step 2.1 — Create Your Flutter Project

Open a terminal in the folder where you want your project:

```bash
flutter create ceb_power_tracker
cd ceb_power_tracker
```

Now open VS Code in this folder:
```bash
code .
```

---

### Step 2.2 — Understand the File Structure

```
ceb_power_tracker/
├── android/             ← Android-specific native code (rarely touch)
├── ios/                 ← iOS code (ignore for now)
├── lib/                 ← 🎯 YOUR ENTIRE APP LIVES HERE
│   └── main.dart        ← Entry point of the app
├── test/                ← Unit tests
├── pubspec.yaml         ← Project config + dependencies (like package.json)
└── README.md
```

**Your `lib/` folder will grow to look like this:**
```
lib/
├── main.dart
├── models/
│   └── schedule_model.dart
├── screens/
│   ├── home_screen.dart
│   ├── schedule_screen.dart
│   └── settings_screen.dart
├── services/
│   ├── api_service.dart
│   ├── notification_service.dart
│   └── cache_service.dart
├── providers/
│   └── schedule_provider.dart
└── widgets/
    ├── schedule_card.dart
    └── area_selector.dart
```

> **Mentor's Note:** *"This folder structure is called 'feature-layered architecture'. It separates concerns: models hold data shapes, screens hold UI, services hold logic, providers hold state. Follow this from day one and your future self will thank you."*

---

### Step 2.3 — Dart Basics You Need Right Now

Flutter uses **Dart**. Here's what you need before writing any app code:

**Variables:**
```dart
String district = "Colombo";     // Text
int cutDuration = 2;             // Whole number
double voltage = 220.5;          // Decimal
bool isScheduled = true;         // True/False
List<String> areas = ["Nugegoda", "Maharagama"];  // List
```

**Functions:**
```dart
String getGreeting(String name) {
  return "Hello, $name!";   // $ inserts variable into string
}

// Arrow shorthand for one-liners:
String getGreeting(String name) => "Hello, $name!";
```

**Classes (Models):**
```dart
class PowerCut {
  final String area;
  final String startTime;
  final String endTime;

  PowerCut({
    required this.area,
    required this.startTime,
    required this.endTime,
  });
}
```

**Async/Await (for API calls):**
```dart
Future<String> fetchSchedule() async {
  // 'await' pauses until the result comes back
  final response = await http.get(Uri.parse('https://api.example.com/schedule'));
  return response.body;
}
```

**Null Safety (Dart's superpower):**
```dart
String? name;        // Can be null (optional)
String district;     // Cannot be null (required)

// Safe access:
print(name?.length); // Won't crash if name is null
```

---

## 📦 PHASE 3 — Adding Dependencies

> **Mentor's Note:** *"Don't add packages you don't understand. Each one is a responsibility. We'll add only what we need."*

---

### Step 3.1 — Edit `pubspec.yaml`

Open `pubspec.yaml` and replace the `dependencies` section:

```yaml
name: ceb_power_tracker
description: A power cut schedule tracker for Sri Lanka
version: 1.0.0+1

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter

  # HTTP requests to fetch schedule data
  http: ^1.1.0

  # State management — clean and simple
  provider: ^6.1.1

  # Local storage for saving selected area
  shared_preferences: ^2.2.2

  # Local push notifications
  flutter_local_notifications: ^17.0.0

  # Beautiful icons
  cupertino_icons: ^1.0.6

  # Timezone support (required for scheduled notifications)
  timezone: ^0.9.3

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.0

flutter:
  uses-material-design: true
```

Now install the packages:
```bash
flutter pub get
```

> **Mentor's Note:** *"You'll see this command run many times. It downloads packages from pub.dev — Dart's official package registry. Think of it as npm for Dart."*

---

## 🧩 PHASE 4 — Building the App Layer by Layer

> **Mentor's Note:** *"We build from the inside out: data first, then logic, then UI. Never the other way."*

---

### Step 4.1 — The Data Model

Create `lib/models/schedule_model.dart`:

```dart
/// Represents a single power cut event
class PowerCut {
  final String area;
  final String district;
  final DateTime startTime;
  final DateTime endTime;
  final String group; // CEB assigns areas to groups (A, B, C...)

  PowerCut({
    required this.area,
    required this.district,
    required this.startTime,
    required this.endTime,
    required this.group,
  });

  /// How long this cut lasts in minutes
  int get durationMinutes => endTime.difference(startTime).inMinutes;

  /// Is this cut happening right now?
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  /// Is this cut upcoming today?
  bool get isUpcoming {
    final now = DateTime.now();
    return startTime.isAfter(now);
  }

  /// Parse from JSON (coming from our API)
  factory PowerCut.fromJson(Map<String, dynamic> json) {
    return PowerCut(
      area: json['area'] as String,
      district: json['district'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      group: json['group'] as String,
    );
  }

  /// Convert to JSON (for caching)
  Map<String, dynamic> toJson() {
    return {
      'area': area,
      'district': district,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime.toIso8601String(),
      'group': group,
    };
  }

  @override
  String toString() => 'PowerCut($area: $startTime → $endTime)';
}
```

> **Mentor's Note:** *"`fromJson` and `toJson` are patterns you'll use in every Flutter app. They convert between Dart objects and raw JSON data. Learn them by heart."*

---

### Step 4.2 — The Cache Service

Create `lib/services/cache_service.dart`:

```dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/schedule_model.dart';

/// Saves and loads data locally on the device
/// This makes the app work offline after first use
class CacheService {
  static const String _scheduleCacheKey = 'cached_schedule';
  static const String _selectedDistrictKey = 'selected_district';
  static const String _selectedAreaKey = 'selected_area';
  static const String _lastFetchedKey = 'last_fetched';

  /// Save a list of power cuts to local storage
  Future<void> saveSchedule(List<PowerCut> cuts) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = cuts.map((cut) => cut.toJson()).toList();
    await prefs.setString(_scheduleCacheKey, jsonEncode(jsonList));
    await prefs.setString(_lastFetchedKey, DateTime.now().toIso8601String());
  }

  /// Load cached power cuts from local storage
  Future<List<PowerCut>> loadCachedSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_scheduleCacheKey);

    if (cached == null) return []; // No cache yet

    final List<dynamic> jsonList = jsonDecode(cached);
    return jsonList.map((json) => PowerCut.fromJson(json)).toList();
  }

  /// Check if cache is still fresh (less than 6 hours old)
  Future<bool> isCacheFresh() async {
    final prefs = await SharedPreferences.getInstance();
    final lastFetched = prefs.getString(_lastFetchedKey);

    if (lastFetched == null) return false;

    final fetchedAt = DateTime.parse(lastFetched);
    final age = DateTime.now().difference(fetchedAt);
    return age.inHours < 6;
  }

  /// Save user's selected district
  Future<void> saveDistrict(String district) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedDistrictKey, district);
  }

  /// Load user's selected district
  Future<String?> loadDistrict() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedDistrictKey);
  }

  /// Save user's selected area
  Future<void> saveArea(String area) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedAreaKey, area);
  }

  /// Load user's selected area
  Future<String?> loadArea() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedAreaKey);
  }
}
```

---

### Step 4.3 — The API Service

> **Mentor's Note:** *"The real CEB doesn't have a public API yet. So you have two choices as a CS student: (1) manually curate schedule data into a free JSON API, or (2) build a simple backend. We'll use option 1 — a free static JSON API hosted on Render.com. In a real product, you'd scrape the CEB website and auto-update it."*

Create `lib/services/api_service.dart`:

```dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/schedule_model.dart';

/// Fetches power cut schedule from the API
class ApiService {
  // We'll host our schedule JSON here for free on Render.com
  // Replace with your actual deployed URL
  static const String _baseUrl = 'https://ceb-schedule-api.onrender.com';

  /// Fetch schedule for a specific district and area
  Future<List<PowerCut>> fetchSchedule({
    required String district,
    required String area,
  }) async {
    final uri = Uri.parse(
      '$_baseUrl/schedule?district=${Uri.encodeComponent(district)}&area=${Uri.encodeComponent(area)}',
    );

    try {
      final response = await http.get(uri).timeout(
        const Duration(seconds: 10), // Don't wait forever
        onTimeout: () => throw Exception('Request timed out'),
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);
        final List<dynamic> cuts = data['power_cuts'];
        return cuts.map((json) => PowerCut.fromJson(json)).toList();
      } else {
        throw Exception('Server error: ${response.statusCode}');
      }
    } on Exception catch (e) {
      // Rethrow with a friendly message
      throw Exception('Failed to load schedule: $e');
    }
  }

  /// Fetch list of all available districts
  Future<List<String>> fetchDistricts() async {
    final uri = Uri.parse('$_baseUrl/districts');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<String>();
    }
    throw Exception('Failed to load districts');
  }

  /// Fetch areas within a district
  Future<List<String>> fetchAreas(String district) async {
    final uri = Uri.parse(
      '$_baseUrl/areas?district=${Uri.encodeComponent(district)}',
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final List<dynamic> data = jsonDecode(response.body);
      return data.cast<String>();
    }
    throw Exception('Failed to load areas');
  }
}
```

---

### Step 4.4 — The Notification Service

Create `lib/services/notification_service.dart`:

```dart
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import '../models/schedule_model.dart';

/// Handles all push notification logic
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  /// Initialize notifications — call this once at app startup
  static Future<void> initialize() async {
    // Initialize timezone database
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Colombo')); // Sri Lanka timezone

    const AndroidInitializationSettings androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings settings = InitializationSettings(
      android: androidSettings,
    );

    await _plugin.initialize(settings);
  }

  /// Schedule a notification 15 minutes before a power cut
  static Future<void> scheduleNotification(PowerCut cut) async {
    // Calculate 15 minutes before the power cut
    final notifyAt = cut.startTime.subtract(const Duration(minutes: 15));

    // Don't schedule notifications in the past
    if (notifyAt.isBefore(DateTime.now())) return;

    final tzNotifyAt = tz.TZDateTime.from(notifyAt, tz.local);

    await _plugin.zonedSchedule(
      cut.startTime.millisecondsSinceEpoch ~/ 1000, // Unique ID
      '⚡ Power Cut in 15 Minutes',
      '${cut.area} will lose power at ${_formatTime(cut.startTime)} for ${cut.durationMinutes} minutes.',
      tzNotifyAt,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'power_cut_channel',       // Channel ID
          'Power Cut Alerts',        // Channel name (shown in Android settings)
          channelDescription: 'Alerts before scheduled power cuts',
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Cancel all scheduled notifications
  static Future<void> cancelAll() async {
    await _plugin.cancelAll();
  }

  /// Schedule notifications for all upcoming cuts
  static Future<void> scheduleAllNotifications(List<PowerCut> cuts) async {
    await cancelAll(); // Clear old ones first
    for (final cut in cuts.where((c) => c.isUpcoming)) {
      await scheduleNotification(cut);
    }
  }

  static String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
```

---

### Step 4.5 — The State Provider

> **Mentor's Note:** *"Provider is the 'single source of truth' for your app's data. Instead of passing data from screen to screen manually, the Provider holds it and any screen can access it. This is state management — one of the most important concepts in app development."*

Create `lib/providers/schedule_provider.dart`:

```dart
import 'package:flutter/foundation.dart';
import '../models/schedule_model.dart';
import '../services/api_service.dart';
import '../services/cache_service.dart';
import '../services/notification_service.dart';

enum LoadState { initial, loading, loaded, error }

/// The brain of the app — holds all schedule data and loading state
class ScheduleProvider extends ChangeNotifier {
  final ApiService _api = ApiService();
  final CacheService _cache = CacheService();

  LoadState _state = LoadState.initial;
  List<PowerCut> _allCuts = [];
  String? _selectedDistrict;
  String? _selectedArea;
  String? _errorMessage;

  // Getters — screens read these
  LoadState get state => _state;
  String? get selectedDistrict => _selectedDistrict;
  String? get selectedArea => _selectedArea;
  String? get errorMessage => _errorMessage;

  /// Today's power cuts for the selected area
  List<PowerCut> get todayCuts {
    final today = DateTime.now();
    return _allCuts.where((cut) {
      return cut.startTime.year == today.year &&
          cut.startTime.month == today.month &&
          cut.startTime.day == today.day;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// Tomorrow's power cuts
  List<PowerCut> get tomorrowCuts {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return _allCuts.where((cut) {
      return cut.startTime.year == tomorrow.year &&
          cut.startTime.month == tomorrow.month &&
          cut.startTime.day == tomorrow.day;
    }).toList()
      ..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// The currently active power cut (if any)
  PowerCut? get activeCut {
    try {
      return _allCuts.firstWhere((cut) => cut.isActive);
    } catch (_) {
      return null; // No active cut
    }
  }

  /// Load saved preferences and fetch schedule
  Future<void> initialize() async {
    _selectedDistrict = await _cache.loadDistrict();
    _selectedArea = await _cache.loadArea();
    notifyListeners();

    if (_selectedDistrict != null && _selectedArea != null) {
      await fetchSchedule();
    }
  }

  /// Change the selected district and area
  Future<void> selectLocation(String district, String area) async {
    _selectedDistrict = district;
    _selectedArea = area;
    await _cache.saveDistrict(district);
    await _cache.saveArea(area);
    notifyListeners();
    await fetchSchedule();
  }

  /// Fetch schedule from API or cache
  Future<void> fetchSchedule({bool forceRefresh = false}) async {
    if (_selectedDistrict == null || _selectedArea == null) return;

    _state = LoadState.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      // Use cache if it's fresh and we're not forcing a refresh
      if (!forceRefresh && await _cache.isCacheFresh()) {
        _allCuts = await _cache.loadCachedSchedule();
        _state = LoadState.loaded;
        notifyListeners();
        return;
      }

      // Fetch fresh data from API
      _allCuts = await _api.fetchSchedule(
        district: _selectedDistrict!,
        area: _selectedArea!,
      );

      // Save to cache
      await _cache.saveSchedule(_allCuts);

      // Schedule notifications for upcoming cuts
      await NotificationService.scheduleAllNotifications(_allCuts);

      _state = LoadState.loaded;
    } on Exception catch (e) {
      // Try loading from cache as fallback
      final cached = await _cache.loadCachedSchedule();
      if (cached.isNotEmpty) {
        _allCuts = cached;
        _state = LoadState.loaded;
        _errorMessage = 'Showing cached data (offline mode)';
      } else {
        _state = LoadState.error;
        _errorMessage = e.toString();
      }
    }

    notifyListeners();
  }
}
```

---

### Step 4.6 — Building the Screens

#### Main Entry Point — `lib/main.dart`

```dart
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
        routes: {
          '/settings': (_) => const SettingsScreen(),
        },
      ),
    );
  }
}
```

---

#### Home Screen — `lib/screens/home_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../widgets/schedule_card.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('⚡ CEB Power Tracker'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
            tooltip: 'Settings',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ScheduleProvider>().fetchSchedule(forceRefresh: true);
            },
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Consumer<ScheduleProvider>(
        builder: (context, provider, _) {
          // No area selected yet
          if (provider.selectedDistrict == null) {
            return _buildNoAreaSelected(context);
          }

          // Loading
          if (provider.state == LoadState.loading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Error with no cache
          if (provider.state == LoadState.error) {
            return _buildError(context, provider.errorMessage ?? 'Unknown error');
          }

          // Loaded successfully
          return _buildScheduleView(context, provider);
        },
      ),
    );
  }

  Widget _buildNoAreaSelected(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.location_off, size: 64, color: Colors.grey),
          const SizedBox(height: 16),
          const Text(
            'Select your area to get started',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          ElevatedButton.icon(
            icon: const Icon(Icons.settings),
            label: const Text('Go to Settings'),
            onPressed: () => Navigator.pushNamed(context, '/settings'),
          ),
        ],
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.wifi_off, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () =>
                  context.read<ScheduleProvider>().fetchSchedule(forceRefresh: true),
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScheduleView(BuildContext context, ScheduleProvider provider) {
    return RefreshIndicator(
      onRefresh: () => provider.fetchSchedule(forceRefresh: true),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Offline banner
          if (provider.errorMessage != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi_off, color: Colors.orange),
                  const SizedBox(width: 8),
                  Text(provider.errorMessage!,
                      style: const TextStyle(color: Colors.orange)),
                ],
              ),
            ),

          // Active cut banner
          if (provider.activeCut != null)
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.red),
              ),
              child: Row(
                children: [
                  const Icon(Icons.bolt, color: Colors.red, size: 28),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Power Cut Active Now',
                          style: TextStyle(
                              fontWeight: FontWeight.bold, color: Colors.red)),
                      Text(
                        'Ends at ${_formatTime(provider.activeCut!.endTime)}',
                        style: const TextStyle(color: Colors.red),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // Area info
          Text(
            '${provider.selectedArea}, ${provider.selectedDistrict}',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 16),

          // Today's schedule
          Text("Today's Schedule",
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),

          if (provider.todayCuts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('✅ No power cuts scheduled for today!',
                  style: TextStyle(color: Colors.green)),
            )
          else
            ...provider.todayCuts
                .map((cut) => ScheduleCard(cut: cut)),

          const SizedBox(height: 24),

          // Tomorrow's schedule
          Text("Tomorrow's Schedule",
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),

          if (provider.tomorrowCuts.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Text('✅ No power cuts scheduled for tomorrow!',
                  style: TextStyle(color: Colors.green)),
            )
          else
            ...provider.tomorrowCuts
                .map((cut) => ScheduleCard(cut: cut)),
        ],
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
```

---

#### Schedule Card Widget — `lib/widgets/schedule_card.dart`

```dart
import 'package:flutter/material.dart';
import '../models/schedule_model.dart';

class ScheduleCard extends StatelessWidget {
  final PowerCut cut;

  const ScheduleCard({super.key, required this.cut});

  @override
  Widget build(BuildContext context) {
    Color cardColor;
    IconData icon;

    if (cut.isActive) {
      cardColor = Colors.red.shade50;
      icon = Icons.bolt;
    } else if (cut.isUpcoming) {
      cardColor = Colors.orange.shade50;
      icon = Icons.schedule;
    } else {
      cardColor = Colors.grey.shade100;
      icon = Icons.check_circle;
    }

    return Card(
      color: cardColor,
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon,
            color: cut.isActive
                ? Colors.red
                : cut.isUpcoming
                    ? Colors.orange
                    : Colors.grey),
        title: Text(
          '${_formatTime(cut.startTime)} – ${_formatTime(cut.endTime)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text('Duration: ${cut.durationMinutes} minutes'),
        trailing: Chip(
          label: Text('Group ${cut.group}'),
          backgroundColor: Colors.blue.shade50,
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
```

---

#### Settings Screen — `lib/screens/settings_screen.dart`

```dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/schedule_provider.dart';
import '../services/api_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _api = ApiService();

  String? _selectedDistrict;
  String? _selectedArea;
  List<String> _districts = [];
  List<String> _areas = [];
  bool _loadingDistricts = true;
  bool _loadingAreas = false;

  @override
  void initState() {
    super.initState();
    _loadDistricts();

    // Pre-fill current selections
    final provider = context.read<ScheduleProvider>();
    _selectedDistrict = provider.selectedDistrict;
    _selectedArea = provider.selectedArea;
  }

  Future<void> _loadDistricts() async {
    try {
      final districts = await _api.fetchDistricts();
      setState(() {
        _districts = districts;
        _loadingDistricts = false;
      });

      // If a district is already selected, load its areas
      if (_selectedDistrict != null) {
        await _loadAreas(_selectedDistrict!);
      }
    } catch (e) {
      setState(() => _loadingDistricts = false);
    }
  }

  Future<void> _loadAreas(String district) async {
    setState(() => _loadingAreas = true);
    try {
      final areas = await _api.fetchAreas(district);
      setState(() {
        _areas = areas;
        _loadingAreas = false;
      });
    } catch (e) {
      setState(() => _loadingAreas = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Select Your Location',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            const Text(
                'Choose your district and area to receive accurate power cut schedules.'),
            const SizedBox(height: 24),

            // District Dropdown
            if (_loadingDistricts)
              const CircularProgressIndicator()
            else
              DropdownButtonFormField<String>(
                value: _selectedDistrict,
                decoration: const InputDecoration(
                  labelText: 'District',
                  border: OutlineInputBorder(),
                ),
                items: _districts
                    .map((d) => DropdownMenuItem(value: d, child: Text(d)))
                    .toList(),
                onChanged: (district) async {
                  setState(() {
                    _selectedDistrict = district;
                    _selectedArea = null;
                    _areas = [];
                  });
                  if (district != null) await _loadAreas(district);
                },
              ),

            const SizedBox(height: 16),

            // Area Dropdown
            if (_loadingAreas)
              const CircularProgressIndicator()
            else
              DropdownButtonFormField<String>(
                value: _selectedArea,
                decoration: const InputDecoration(
                  labelText: 'Area',
                  border: OutlineInputBorder(),
                ),
                items: _areas
                    .map((a) => DropdownMenuItem(value: a, child: Text(a)))
                    .toList(),
                onChanged: _selectedDistrict == null
                    ? null
                    : (area) => setState(() => _selectedArea = area),
                hint: _selectedDistrict == null
                    ? const Text('Select district first')
                    : null,
              ),

            const SizedBox(height: 24),

            // Save Button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: const Icon(Icons.save),
                label: const Text('Save & Get Schedule'),
                onPressed: (_selectedDistrict != null && _selectedArea != null)
                    ? () async {
                        await context.read<ScheduleProvider>().selectLocation(
                              _selectedDistrict!,
                              _selectedArea!,
                            );
                        if (context.mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                                content: Text('Location saved! Fetching schedule...')),
                          );
                        }
                      }
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

---

## 🔧 PHASE 5 — Android Permissions Setup

> **Mentor's Note:** *"Android is strict about permissions. You must declare what your app needs — or it will silently fail."*

### Step 5.1 — Edit `android/app/src/main/AndroidManifest.xml`

Add these inside the `<manifest>` tag (before `<application>`):

```xml
<manifest xmlns:android="http://schemas.android.com/apk/res/android">

    <!-- Internet access for API calls -->
    <uses-permission android:name="android.permission.INTERNET"/>

    <!-- Exact alarm for scheduled notifications -->
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.USE_EXACT_ALARM"/>

    <!-- Keep notifications working when phone is asleep -->
    <uses-permission android:name="android.permission.WAKE_LOCK"/>

    <!-- Post notifications (required on Android 13+) -->
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>

    <application ...>
```

---

## 🚀 PHASE 6 — Running and Testing Your App

### Step 6.1 — Run on Emulator

1. Open Android Studio → Start your AVD (emulator)
2. In VS Code terminal:
```bash
flutter devices          # Lists available devices
flutter run              # Runs on the first connected device
```

Or run with hot reload (fastest for development):
```bash
flutter run --debug
```

> **Hot Reload** = Press `r` in terminal → Changes appear instantly without restarting  
> **Hot Restart** = Press `R` → Full app restart, faster than re-running

### Step 6.2 — Run on Real Android Phone

1. On your phone: Settings → About Phone → Tap "Build Number" 7 times
2. Developer Options → Enable "USB Debugging"
3. Connect phone via USB
4. Run `flutter devices` — your phone should appear
5. Run `flutter run`

---

## 🌐 PHASE 7 — Free Backend Setup on Render.com

> **Mentor's Note:** *"You don't need a paid server. Render.com gives free hosting for small APIs. We'll create a simple JSON API that stores CEB schedule data."*

### Step 7.1 — Create Your Schedule API (Node.js + Express)

Create a new folder `ceb-api/` (separate from your Flutter project):

**`ceb-api/server.js`:**
```javascript
const express = require('express');
const app = express();
const PORT = process.env.PORT || 3000;

// Sample schedule data (you'll update this weekly based on CEB announcements)
const scheduleData = {
  districts: ["Colombo", "Gampaha", "Kalutara", "Kandy"],
  areas: {
    "Colombo": ["Nugegoda", "Maharagama", "Dehiwala", "Borella", "Kotte"],
    "Gampaha": ["Negombo", "Wattala", "Ragama", "Ja-Ela"],
  },
  schedule: [
    {
      area: "Nugegoda",
      district: "Colombo",
      group: "A",
      start_time: "2025-01-15T08:00:00+05:30",
      end_time: "2025-01-15T10:30:00+05:30"
    },
    {
      area: "Nugegoda",
      district: "Colombo",
      group: "A",
      start_time: "2025-01-15T17:00:00+05:30",
      end_time: "2025-01-15T19:30:00+05:30"
    }
    // Add more entries here
  ]
};

app.get('/districts', (req, res) => {
  res.json(scheduleData.districts);
});

app.get('/areas', (req, res) => {
  const { district } = req.query;
  res.json(scheduleData.areas[district] || []);
});

app.get('/schedule', (req, res) => {
  const { district, area } = req.query;
  const cuts = scheduleData.schedule.filter(
    s => s.district === district && s.area === area
  );
  res.json({ power_cuts: cuts });
});

app.listen(PORT, () => console.log(`Server running on port ${PORT}`));
```

**`ceb-api/package.json`:**
```json
{
  "name": "ceb-schedule-api",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": { "start": "node server.js" },
  "dependencies": { "express": "^4.18.2" }
}
```

### Step 7.2 — Deploy to Render.com (Free)

1. Push your `ceb-api/` folder to a GitHub repo
2. Go to [render.com](https://render.com) → Sign up (free)
3. New → Web Service → Connect your GitHub repo
4. Settings:
   - **Build Command:** `npm install`
   - **Start Command:** `npm start`
   - **Instance Type:** Free
5. Deploy → Copy your live URL (e.g. `https://ceb-schedule-api.onrender.com`)
6. Paste this URL into `api_service.dart` as `_baseUrl`

---

## 📦 PHASE 8 — Building the Release APK

> **Mentor's Note:** *"A debug APK is huge and slow. A release APK is optimized and what you'd share with users."*

### Step 8.1 — Build the APK

```bash
flutter build apk --release
```

The APK will be at:
```
build/app/outputs/flutter-apk/app-release.apk
```

For smaller downloads, build split APKs (one per CPU architecture):
```bash
flutter build apk --split-per-abi
```

### Step 8.2 — Install on Your Phone

```bash
flutter install
```
Or just copy the `.apk` file to your phone and open it.

> **To publish to Play Store:** You'd need a Google Developer account ($25 one-time fee) and a signed APK. For now, share the `.apk` directly with friends to test.

---

## 🧪 PHASE 9 — Testing

> **Mentor's Note:** *"Untested code is broken code waiting to be discovered. Write at least basic tests."*

Create `test/schedule_model_test.dart`:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ceb_power_tracker/models/schedule_model.dart';

void main() {
  group('PowerCut model', () {
    test('correctly calculates duration', () {
      final cut = PowerCut(
        area: 'Nugegoda',
        district: 'Colombo',
        startTime: DateTime(2025, 1, 15, 8, 0),
        endTime: DateTime(2025, 1, 15, 10, 30),
        group: 'A',
      );

      expect(cut.durationMinutes, equals(150)); // 2.5 hours = 150 minutes
    });

    test('fromJson creates correct object', () {
      final json = {
        'area': 'Maharagama',
        'district': 'Colombo',
        'group': 'B',
        'start_time': '2025-01-15T17:00:00',
        'end_time': '2025-01-15T19:30:00',
      };

      final cut = PowerCut.fromJson(json);
      expect(cut.area, equals('Maharagama'));
      expect(cut.durationMinutes, equals(150));
    });
  });
}
```

Run tests:
```bash
flutter test
```

---

## 🎓 PHASE 10 — What You've Learned

You've now built a full Flutter app from scratch. Here's what you practiced:

| Concept | Where You Used It |
|---|---|
| Dart language basics | Models, services |
| Flutter widgets | Screens, cards |
| Async/await | API calls, cache |
| State management (Provider) | ScheduleProvider |
| Local storage | CacheService |
| Push notifications | NotificationService |
| REST API design | ceb-api/server.js |
| Free cloud deployment | Render.com |
| Android permissions | AndroidManifest |
| Unit testing | test/ folder |

---

## 🚩 Next Steps — Growing as a Developer

> **Mentor's Final Words:** *"You've solved a real problem affecting millions of Sri Lankans. That's not a student project — that's real software. Here's what comes next."*

**Immediate improvements:**
- Add a web scraper that auto-pulls the CEB schedule PDF weekly
- Support Sinhala and Tamil languages (`flutter_localizations`)
- Add a widget for the phone's home screen (`home_widget` package)
- Add analytics to see which areas are searched most (`firebase_analytics` — free tier)

**Deeper Flutter skills to learn next:**
1. Navigation 2.0 (go_router package)
2. Firebase Firestore (free tier — for real-time shared data)
3. Flutter animations (AnimationController, Tween)
4. Responsive layouts (for tablets)

**Open source it:**
- Put this on GitHub with a good README
- Sri Lankans will use it, report bugs, and maybe contribute
- It becomes your portfolio piece

**The bigger vision:**
You've proven you can identify a national-scale problem and build a technical solution. That thinking — not just the code — is what makes a great CS graduate.

---

## 📚 Quick Reference

```bash
flutter create <project>      # Create new project
flutter pub get               # Install dependencies
flutter run                   # Run app
flutter run -d chrome         # Run as web app
flutter build apk --release   # Build release APK
flutter test                  # Run all tests
flutter clean                 # Clean build cache
dart format lib/              # Auto-format all Dart files
flutter analyze               # Check for code issues
```

---

*Built for Sri Lankan CS students who want to solve real problems.* 🇱🇰⚡
