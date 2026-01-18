class WheelchairData {
  final double batteryVoltage;
  final double speed;
  final bool isMoving;
  final DateTime timestamp;
  
  WheelchairData({
    required this.batteryVoltage,
    required this.speed,
    required this.isMoving,
    required this.timestamp,
  });
  
  double get batteryPercentage {
    // 12.6V = 100%, 11.4V = 0%
    return ((batteryVoltage - 11.4) / (12.6 - 11.4) * 100).clamp(0, 100);
  }
}