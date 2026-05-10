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
    }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));
  }

  /// Tomorrow's power cuts
  List<PowerCut> get tomorrowCuts {
    final tomorrow = DateTime.now().add(const Duration(days: 1));
    return _allCuts.where((cut) {
      return cut.startTime.year == tomorrow.year &&
          cut.startTime.month == tomorrow.month &&
          cut.startTime.day == tomorrow.day;
    }).toList()..sort((a, b) => a.startTime.compareTo(b.startTime));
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
