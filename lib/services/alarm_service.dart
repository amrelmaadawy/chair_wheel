import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

class AlarmService {
  final StreamController<Map<String, dynamic>> _alarmController = 
      StreamController<Map<String, dynamic>>.broadcast();
  
  // حدود الإنذار الافتراضية
  double _maxHeartRate = 120;
  double _minOxygen = 94;
  double _maxTemperature = 38;
  bool _alarmEnabled = true;
  
  AlarmService() {
    _loadSettings();
  }
  
  // تحميل الإعدادات من الذاكرة
  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _maxHeartRate = prefs.getDouble('maxHeartRate') ?? 120;
    _minOxygen = prefs.getDouble('minOxygen') ?? 94;
    _maxTemperature = prefs.getDouble('maxTemperature') ?? 38;
    _alarmEnabled = prefs.getBool('alarmEnabled') ?? true;
  }
  
  // حفظ الإعدادات
  Future<void> saveSettings({
    double? maxHeartRate,
    double? minOxygen,
    double? maxTemperature,
    bool? alarmEnabled,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    
    if (maxHeartRate != null) {
      _maxHeartRate = maxHeartRate;
      await prefs.setDouble('maxHeartRate', maxHeartRate);
    }
    
    if (minOxygen != null) {
      _minOxygen = minOxygen;
      await prefs.setDouble('minOxygen', minOxygen);
    }
    
    if (maxTemperature != null) {
      _maxTemperature = maxTemperature;
      await prefs.setDouble('maxTemperature', maxTemperature);
    }
    
    if (alarmEnabled != null) {
      _alarmEnabled = alarmEnabled;
      await prefs.setBool('alarmEnabled', alarmEnabled);
    }
  }
  
  // فحص بيانات المستشعرات وإطلاق الإنذار إذا لزم
  void checkSensorData(Map<String, dynamic> sensorData) {
    if (!_alarmEnabled) return;
    
    double hr = sensorData['heartRate'] ?? 0;
    double o2 = sensorData['oxygenLevel'] ?? 0;
    double temp = sensorData['temperature'] ?? 0;
    
    List<String> alarms = [];
    
    if (hr > _maxHeartRate) {
      alarms.add('High Heart Rate: ${hr.toStringAsFixed(0)} BPM');
    }
    
    if (o2 < _minOxygen) {
      alarms.add('Low Oxygen: ${o2.toStringAsFixed(1)}%');
    }
    
    if (temp > _maxTemperature) {
      alarms.add('High Temperature: ${temp.toStringAsFixed(1)}°C');
    }
    
    if (alarms.isNotEmpty) {
      _triggerAlarm({
        'type': 'HEALTH_ALARM',
        'timestamp': DateTime.now(),
        'alarms': alarms,
        'data': sensorData,
      });
    }
  }
  
  // إطلاق إنذار
  void _triggerAlarm(Map<String, dynamic> alarmData) {
    if (_alarmController.hasListener) {
      _alarmController.add(alarmData);
    }
  }
  
  // تيار الإنذارات
  Stream<Map<String, dynamic>> get alarmStream => _alarmController.stream;
  
  // Getters للإعدادات
  double get maxHeartRate => _maxHeartRate;
  double get minOxygen => _minOxygen;
  double get maxTemperature => _maxTemperature;
  bool get alarmEnabled => _alarmEnabled;
  
  // تنبيه مرئي
  static void showAlarmDialog(BuildContext context, Map<String, dynamic> alarmData) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.warning, color: Colors.red, size: 30),
            SizedBox(width: 10),
            Text('HEALTH ALARM!', style: TextStyle(color: Colors.red)),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (String alarm in alarmData['alarms'])
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text('• $alarm'),
              ),
            const SizedBox(height: 10),
            Text('Time: ${DateTime.now().hour}:${DateTime.now().minute}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              // يمكنك إضافة إجراء إضافي هنا
            },
            child: const Text('SILENCE (5min)'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }
  
  // إغلاق الخدمة
  void dispose() {
    _alarmController.close();
  }
}