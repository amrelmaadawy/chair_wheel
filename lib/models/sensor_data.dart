class SensorData {
  final double temperature;
  final double heartRate;
  final double oxygenLevel;
  final int ecgValue;
  final DateTime timestamp;
  
  SensorData({
    required this.temperature,
    required this.heartRate,
    required this.oxygenLevel,
    required this.ecgValue,
    required this.timestamp,
  });
  
  Map<String, dynamic> toJson() {
    return {
      'temperature': temperature,
      'heartRate': heartRate,
      'oxygenLevel': oxygenLevel,
      'ecgValue': ecgValue,
      'timestamp': timestamp.toIso8601String(),
    };
  }
  
  factory SensorData.fromJson(Map<String, dynamic> json) {
    return SensorData(
      temperature: json['temperature']?.toDouble() ?? 0.0,
      heartRate: json['heartRate']?.toDouble() ?? 0.0,
      oxygenLevel: json['oxygenLevel']?.toDouble() ?? 0.0,
      ecgValue: json['ecgValue'] ?? 0,
      timestamp: DateTime.parse(json['timestamp']),
    );
  }
}