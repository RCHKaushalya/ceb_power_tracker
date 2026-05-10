import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/schedule_model.dart';

class CacheService {
  static const String _scheduleCacheKey = 'cache_schedule';
  static const String _selectedDistrictKey = 'selected_district';
  static const String _selectedAreaKey = 'selected_area';
  static const String _lastFetchedKey = 'last_fetched';

  // Save list of power cuts to local storage
  Future<void> saveSchedule(List<PowerCut> cuts) async {
    final prefs = await SharedPreferences.getInstance();
    final jsonList = cuts.map((cut) => cut.toJson()).toList();
    await prefs.setString(_scheduleCacheKey, jsonEncode(jsonList));
    await prefs.setString(_lastFetchedKey, DateTime.now().toIso8601String());
  }

  // Load list of power cuts from local storage
  Future<List<PowerCut>> loadCachedSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final cached = prefs.getString(_scheduleCacheKey);

    if (cached == null) return [];

    final List<dynamic> jsonList = jsonDecode(cached);
    return jsonList.map((json) => PowerCut.fromJson(json)).toList();
  }

  // Check if cache is fresh (within the last six hour)
  Future<bool> isCacheFresh() async {
    final prefs = await SharedPreferences.getInstance();
    final lastFetched = prefs.getString(_lastFetchedKey);

    if (lastFetched == null) return false;

    final fetchedAt = DateTime.parse(lastFetched);
    final age = DateTime.now().difference(fetchedAt);
    return age.inHours < 6;
  }

  // Save selected district
  Future<void> saveDistrict(String district) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedDistrictKey, district);
  }

  // Load selected district
  Future<String?> loadDistrict() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedDistrictKey);
  }

  // Save selected area
  Future<void> saveArea(String area) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_selectedAreaKey, area);
  }

  // Load selected area
  Future<String?> loadArea() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_selectedAreaKey);
  }
}
