class WearableData {
  final String deviceId;
  final HeartRateData? heartRate;
  final StepsData? steps;
  final BatteryData? battery;
  final SleepData? sleep;
  final DateTime lastUpdated;

  const WearableData({
    required this.deviceId,
    this.heartRate,
    this.steps,
    this.battery,
    this.sleep,
    required this.lastUpdated,
  });

  WearableData copyWith({
    String? deviceId,
    HeartRateData? heartRate,
    StepsData? steps,
    BatteryData? battery,
    SleepData? sleep,
    DateTime? lastUpdated,
  }) {
    return WearableData(
      deviceId: deviceId ?? this.deviceId,
      heartRate: heartRate ?? this.heartRate,
      steps: steps ?? this.steps,
      battery: battery ?? this.battery,
      sleep: sleep ?? this.sleep,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }
}

class HeartRateData {
  final int currentBpm;
  final int minBpm;
  final int maxBpm;
  final int averageBpm;
  final List<HeartRatePoint> history;

  const HeartRateData({
    required this.currentBpm,
    required this.minBpm,
    required this.maxBpm,
    required this.averageBpm,
    this.history = const [],
  });

  String get status {
    if (currentBpm < 60) return 'Low';
    if (currentBpm > 100) return 'High';
    return 'Normal';
  }
}

class HeartRatePoint {
  final DateTime timestamp;
  final int bpm;

  const HeartRatePoint({
    required this.timestamp,
    required this.bpm,
  });
}

class StepsData {
  final int currentSteps;
  final int goalSteps;
  final double distanceKm;
  final int caloriesBurned;
  final List<StepsPoint> history;

  const StepsData({
    required this.currentSteps,
    required this.goalSteps,
    required this.distanceKm,
    required this.caloriesBurned,
    this.history = const [],
  });

  double get progressPercentage => (currentSteps / goalSteps * 100).clamp(0, 100);
  
  bool get goalAchieved => currentSteps >= goalSteps;
}

class StepsPoint {
  final DateTime timestamp;
  final int steps;

  const StepsPoint({
    required this.timestamp,
    required this.steps,
  });
}

class BatteryData {
  final int percentage;
  final bool isCharging;
  final Duration? estimatedTimeLeft;
  final DateTime lastCharged;

  const BatteryData({
    required this.percentage,
    required this.isCharging,
    this.estimatedTimeLeft,
    required this.lastCharged,
  });

  String get status {
    if (isCharging) return 'Charging';
    if (percentage <= 10) return 'Critical';
    if (percentage <= 20) return 'Low';
    if (percentage <= 50) return 'Medium';
    return 'Good';
  }
}

class SleepData {
  final Duration totalSleep;
  final Duration deepSleep;
  final Duration lightSleep;
  final Duration remSleep;
  final int sleepScore;
  final DateTime bedTime;
  final DateTime wakeTime;

  const SleepData({
    required this.totalSleep,
    required this.deepSleep,
    required this.lightSleep,
    required this.remSleep,
    required this.sleepScore,
    required this.bedTime,
    required this.wakeTime,
  });

  String get quality {
    if (sleepScore >= 80) return 'Excellent';
    if (sleepScore >= 70) return 'Good';
    if (sleepScore >= 60) return 'Fair';
    return 'Poor';
  }
}