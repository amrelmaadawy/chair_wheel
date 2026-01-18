import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;

class BluetoothService extends ChangeNotifier {
  fbp.BluetoothDevice? _wheelchairDevice;
  fbp.BluetoothDevice? _sensorDevice;
  StreamSubscription? _wheelchairSubscription;
  StreamSubscription? _sensorSubscription;

  // بيانات حقيقية
  String _batteryVoltage = "0.0V";
  final double _speed = 0.0;
  double _temperature = 0.0;
  double _heartRate = 0.0;
  double _oxygenLevel = 0.0;
  final List<int> _ecgData = [];

  // الحصول على الأجهزة المقترنة
  Future<List<fbp.BluetoothDevice>> getPairedDevices() async {
    try {
      return await fbp.FlutterBluePlus.bondedDevices;
    } catch (e) {
      if (kDebugMode) {
        print('Error getting bonded devices: $e');
      }
      return [];
    }
  }

  // البحث عن أجهزة جديدة (Discovery)
  Stream<fbp.ScanResult> startDiscovery() {
    fbp.FlutterBluePlus.startScan(timeout: const Duration(seconds: 15));
    return fbp.FlutterBluePlus.scanResults.expand((results) => results);
  }

  // إيقاف البحث
  Future<void> cancelDiscovery() async {
    await fbp.FlutterBluePlus.stopScan();
  }

  // الاتصال بالكرسي (HC-05)
  Future<bool> connectToWheelchair(fbp.BluetoothDevice device) async {
    try {
      _wheelchairDevice = device;

      await device.connect(timeout: const Duration(seconds: 15));

      if (kDebugMode) {
        print('Connected to Wheelchair: ${device.platformName}');
      }

      List<fbp.BluetoothService> services = await device.discoverServices();

      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.properties.notify ||
              characteristic.properties.read) {
            await characteristic.setNotifyValue(true);

            _wheelchairSubscription =
                characteristic.lastValueStream.listen((value) {
              String message = String.fromCharCodes(value).trim();
              if (message.startsWith('BAT:')) {
                _batteryVoltage = '${message.replaceFirst('BAT:', '')}V';
                notifyListeners();
              }
              if (kDebugMode) {
                print('Wheelchair: $message');
              }
            });
            break;
          }
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to connect to wheelchair: $e');
      }
      return false;
    }
  }

  // الاتصال بالمستشعرات (ESP32)
  Future<bool> connectToSensors(fbp.BluetoothDevice device) async {
    try {
      _sensorDevice = device;

      await device.connect(timeout: const Duration(seconds: 15));

      if (kDebugMode) {
        print('Connected to Sensors: ${device.platformName}');
      }

      List<fbp.BluetoothService> services = await device.discoverServices();

      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.properties.notify ||
              characteristic.properties.read) {
            await characteristic.setNotifyValue(true);

            _sensorSubscription =
                characteristic.lastValueStream.listen((value) {
              try {
                String jsonString = String.fromCharCodes(value).trim();
                if (jsonString.isNotEmpty) {
                  Map<String, dynamic> sensorData = jsonDecode(jsonString);

                  _temperature = sensorData['temp']?.toDouble() ?? 0.0;
                  _heartRate = sensorData['bpm']?.toDouble() ?? 0.0;
                  _oxygenLevel = sensorData['spo2']?.toDouble() ?? 0.0;

                  int ecgValue = sensorData['ecg'] ?? 0;
                  _ecgData.add(ecgValue);
                  if (_ecgData.length > 100) _ecgData.removeAt(0);

                  notifyListeners();
                }
              } catch (e) {
                if (kDebugMode) {
                  print('Error parsing sensor data: $e');
                }
              }
            });
            break;
          }
        }
      }

      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        print('Failed to connect to sensors: $e');
      }
      return false;
    }
  }

  // إرسال أمر للكرسي
  Future<void> sendWheelchairCommand(String command) async {
    if (_wheelchairDevice == null) return;

    try {
      List<fbp.BluetoothService> services =
          await _wheelchairDevice!.discoverServices();

      for (var service in services) {
        for (var characteristic in service.characteristics) {
          if (characteristic.properties.write ||
              characteristic.properties.writeWithoutResponse) {
            await characteristic.write(command.codeUnits,
                withoutResponse: true);
            if (kDebugMode) {
              print('Command sent: $command');
            }
            return;
          }
        }
      }
    } catch (e) {
      if (kDebugMode) {
        print('Error sending command: $e');
      }
    }
  }

  // Getters للبيانات الحقيقية
  String get batteryVoltage => _batteryVoltage;
  double get speed => _speed;
  double get temperature => _temperature;
  double get heartRate => _heartRate;
  double get oxygenLevel => _oxygenLevel;
  List<int> get ecgData => _ecgData;

  // التوصيل
  bool get isWheelchairConnected => _wheelchairDevice?.isConnected ?? false;
  bool get isSensorConnected => _sensorDevice?.isConnected ?? false;

  @override
  void dispose() {
    _wheelchairSubscription?.cancel();
    _sensorSubscription?.cancel();
    _wheelchairDevice?.disconnect();
    _sensorDevice?.disconnect();
    super.dispose();
  }
}
