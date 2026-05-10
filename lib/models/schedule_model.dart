class PowerCut {
  final String area;
  final String district;
  final DateTime startTime;
  final DateTime endTime;
  final String group;

  PowerCut({
    required this.area,
    required this.district,
    required this.startTime,
    required this.endTime,
    required this.group,
  });

  // Duration in minutes
  int get durationMinutes => endTime.difference(startTime).inMinutes;

  // Check if the power cut is currently active
  bool get isActive {
    final now = DateTime.now();
    return now.isAfter(startTime) && now.isBefore(endTime);
  }

  // Check if the power cut is upcoming today
  bool get isUpcoming {
    final now = DateTime.now();
    return startTime.isAfter(now);
  }

  // Parse from JSON
  factory PowerCut.fromJson(Map<String, dynamic> json) {
    return PowerCut(
      area: json['area'] as String,
      district: json['district'] as String,
      startTime: DateTime.parse(json['start_time'] as String),
      endTime: DateTime.parse(json['end_time'] as String),
      group: json['group'] as String,
    );
  }

  // Convert to JSON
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
  String toString() {
    return 'PowerCut($area: $startTime -> $endTime)';
  }
}
