import 'dart:convert';

import 'package:flutter/foundation.dart';

class DataParser {
  // تحليل بيانات المستشعرات من JSON
  static Map<String, dynamic> parseSensorData(String jsonString) {
    try {
      Map<String, dynamic> data = jsonDecode(jsonString);
      return {
        'temperature': _parseDouble(data['temp']),
        'heartRate': _parseDouble(data['bpm']),
        'oxygenLevel': _parseDouble(data['spo2']),
        'ecgValue': _parseInt(data['ecg']),
        'timestamp': DateTime.now(),
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing sensor data: $e');
      }
      return {
        'temperature': 0.0,
        'heartRate': 0.0,
        'oxygenLevel': 0.0,
        'ecgValue': 0,
        'timestamp': DateTime.now(),
      };
    }
  }

  // تحليل بيانات الكرسي (BAT:12.5)
  static Map<String, dynamic> parseWheelchairData(String dataString) {
    try {
      if (dataString.startsWith('BAT:')) {
        String voltageStr = dataString.replaceFirst('BAT:', '').trim();
        double voltage = double.parse(voltageStr);
        
        return {
          'batteryVoltage': voltage,
          'speed': 0.0, // ستستبدل ببيانات حقيقية
          'isMoving': false,
          'timestamp': DateTime.now(),
        };
      }
      
      // إذا كانت بيانات سرعة
      if (dataString.startsWith('SPD:')) {
        String speedStr = dataString.replaceFirst('SPD:', '').trim();
        double speed = double.parse(speedStr);
        
        return {
          'batteryVoltage': 0.0,
          'speed': speed,
          'isMoving': speed > 0,
          'timestamp': DateTime.now(),
        };
      }
      
      return {
        'batteryVoltage': 0.0,
        'speed': 0.0,
        'isMoving': false,
        'timestamp': DateTime.now(),
      };
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing wheelchair data: $e');
      }
      return {
        'batteryVoltage': 0.0,
        'speed': 0.0,
        'isMoving': false,
        'timestamp': DateTime.now(),
      };
    }
  }

  // دالة مساعدة لتحويل String إلى double
  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // دالة مساعدة لتحويل String إلى int
  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // تحقق من بيانات الإنذار
  static bool checkAlarmConditions(Map<String, dynamic> sensorData, {
    double maxHeartRate = 120,
    double minOxygen = 94,
    double maxTemperature = 38,
  }) {
    double hr = sensorData['heartRate'] ?? 0;
    double o2 = sensorData['oxygenLevel'] ?? 0;
    double temp = sensorData['temperature'] ?? 0;

    return hr > maxHeartRate || o2 < minOxygen || temp > maxTemperature;
  }
}