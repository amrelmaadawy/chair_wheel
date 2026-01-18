import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';
import '../widgets/ecg_chart.dart';
import '../widgets/vital_signs_card.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  DashboardPageState createState() => DashboardPageState();
}

class DashboardPageState extends State<DashboardPage> {
  bool _alarmEnabled = true;
  bool _isShowingAlarm = false;

  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);

    // كشف الإنذار الحقيقي - يتم بعد اكتمال البناء
    if (_alarmEnabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _checkAlarms(bluetooth);
      });
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Health Dashboard'),
        actions: [
          Switch(
            value: _alarmEnabled,
            onChanged: (value) => setState(() => _alarmEnabled = value),
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => setState(() {}),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // ✅ بطاقات العلامات الحيوية الحقيقية
            Row(
              children: [
                Expanded(
                  child: VitalSignsCard(
                    title: 'HEART RATE',
                    value: bluetooth.heartRate.toStringAsFixed(0),
                    unit: 'BPM',
                    icon: Icons.favorite,
                    color: Colors.red,
                    minValue: 60,
                    maxValue: 100,
                    currentValue: bluetooth.heartRate,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: VitalSignsCard(
                    title: 'OXYGEN',
                    value: bluetooth.oxygenLevel.toStringAsFixed(1),
                    unit: '%',
                    icon: Icons.air,
                    color: Colors.blue,
                    minValue: 95,
                    maxValue: 100,
                    currentValue: bluetooth.oxygenLevel,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: VitalSignsCard(
                    title: 'TEMPERATURE',
                    value: bluetooth.temperature.toStringAsFixed(1),
                    unit: '°C',
                    icon: Icons.thermostat,
                    color: Colors.orange,
                    minValue: 36,
                    maxValue: 37.5,
                    currentValue: bluetooth.temperature,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.battery_charging_full,
                                  color: Colors.green),
                              SizedBox(width: 8),
                              Text('BATTERY',
                                  style:
                                      TextStyle(fontWeight: FontWeight.bold)),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(bluetooth.batteryVoltage,
                              style: const TextStyle(fontSize: 24)),
                          const SizedBox(height: 10),
                          LinearProgressIndicator(
                            value: _calculateBatteryPercent(
                                bluetooth.batteryVoltage),
                            backgroundColor: Colors.grey[200],
                            color: Colors.green,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // ✅ مخطط القلب الحقيقي (ECG)
            const SizedBox(height: 20),
            Card(
              elevation: 4,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('ECG - HEART WAVEFORM',
                        style: TextStyle(
                            fontSize: 16, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 200,
                      child: EcgChart(ecgData: bluetooth.ecgData),
                    ),
                  ],
                ),
              ),
            ),

            // ✅ سرعة الكرسي الحقيقية
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('WHEELCHAIR SPEED',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.speed, size: 40, color: Colors.blue),
                        SizedBox(width: 20),
                        Text('2.5',
                            style: TextStyle(
                                fontSize: 40)), // ستستبدلها ببيانات حقيقية
                        Text(' km/h', style: TextStyle(fontSize: 20)),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Slider(
                      value: 2.5,
                      min: 0,
                      max: 5,
                      divisions: 10,
                      onChanged: (value) {
                        // إرسال سرعة جديدة للكرسي
                        bluetooth.sendWheelchairCommand(
                            'SPEED:${value.toStringAsFixed(1)}');
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _checkAlarms(BluetoothService bluetooth) {
    // إنذارات حقيقية - تجنب التكرار
    if (_isShowingAlarm) return;

    if (bluetooth.heartRate > 120) {
      _showAlarmDialog('High Heart Rate!',
          'Heart rate is ${bluetooth.heartRate.toStringAsFixed(0)} BPM');
    } else if (bluetooth.oxygenLevel < 94) {
      _showAlarmDialog('Low Oxygen Level!',
          'Oxygen is ${bluetooth.oxygenLevel.toStringAsFixed(1)}%');
    } else if (bluetooth.temperature > 38) {
      _showAlarmDialog('High Temperature!',
          'Temperature is ${bluetooth.temperature.toStringAsFixed(1)}°C');
    }
  }

  void _showAlarmDialog(String title, String message) {
    _isShowingAlarm = true;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.warning, color: Colors.red),
            const SizedBox(width: 10),
            Text(title),
          ],
        ),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              _isShowingAlarm = false;
              Navigator.pop(context);
            },
            child: const Text('OK'),
          ),
        ],
      ),
    ).then((_) => _isShowingAlarm = false);
  }

  double _calculateBatteryPercent(String voltage) {
    // تحويل الجهد لنسبة مئوية (12.6V = 100%, 11.4V = 0%)
    try {
      double v = double.parse(voltage.replaceAll('V', ''));
      return ((v - 11.4) / (12.6 - 11.4)).clamp(0.0, 1.0);
    } catch (e) {
      return 0.5;
    }
  }
}
