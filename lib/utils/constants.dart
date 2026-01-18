import 'package:flutter/material.dart';

class AppConstants {
  // أسماء أجهزة البلوتوث المتوقعة
  static const List<String> expectedDevices = [
    'HC-05',
    'HC-06',
    'Wheelchair',
    'ESP32',
    'Health_Sensor',
    'MAX30102',
    'Bluetooth',
  ];
  
  // القيم الطبيعية للقياسات
  static const Map<String, Map<String, double>> normalRanges = {
    'heartRate': {'min': 60, 'max': 100, 'criticalMin': 50, 'criticalMax': 120},
    'oxygen': {'min': 95, 'max': 100, 'criticalMin': 90, 'criticalMax': 100},
    'temperature': {'min': 36, 'max': 37.5, 'criticalMin': 35, 'criticalMax': 38},
  };
  
  // ألوان التطبيق
  static const Map<String, Color> appColors = {
    'primary': Color(0xFF2196F3),
    'secondary': Color(0xFF4CAF50),
    'danger': Color(0xFFF44336),
    'warning': Color(0xFFFF9800),
    'success': Color(0xFF4CAF50),
    'dark': Color(0xFF333333),
    'light': Color(0xFFF5F5F5),
  };
  
  // مسارات الصفحات
  static const Map<String, String> routes = {
    'splash': '/',
    'deviceSelector': '/device-selector',
    'control': '/control',
    'dashboard': '/dashboard',
    'reports': '/reports',
    'settings': '/settings',
  };
  
  // رسائل التطبيق
  static const Map<String, String> messages = {
    'bluetoothRequired': 'Bluetooth is required for this app to function',
    'noDevicesFound': 'No Bluetooth devices found. Please pair devices first.',
    'connectionSuccess': 'Connected successfully',
    'connectionFailed': 'Connection failed. Please try again.',
    'dataReceiving': 'Receiving real-time data...',
    'alarmTriggered': 'Health alarm triggered!',
  };
  
  // إعدادات البلوتوث
  static const int baudRateWheelchair = 9600;
  static const int baudRateSensors = 115200;
  static const String dataDelimiter = '\n';
  
  // أحجام التطبيق
  static const double buttonHeight = 50.0;
  static const double cardBorderRadius = 12.0;
  static const double defaultPadding = 16.0;
  
  // فترات التحديث
  static const Duration dataUpdateInterval = Duration(milliseconds: 500);
  static const Duration alarmCheckInterval = Duration(seconds: 5);
}

// إعدادات الإنذار الافتراضية
class AlarmDefaults {
  static const bool enabled = true;
  static const double maxHeartRate = 120;
  static const double minOxygen = 94;
  static const double maxTemperature = 38;
  static const Duration alarmDuration = Duration(minutes: 5);
  static const int maxAlarmsPerHour = 10;
}

// معلومات التطبيق
class AppInfo {
  static const String appName = 'Wheelchair Health Monitor';
  static const String version = '1.0.0';
  static const String buildNumber = '1';
  static const String developer = 'Your Name';
  static const String supportEmail = 'support@wheelchair-app.com';
  static const String website = 'https://your-website.com';
}