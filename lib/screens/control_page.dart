import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';

class ControlPage extends StatelessWidget {
  const ControlPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Wheelchair Control')),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // حالة الاتصال
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildConnectionStatus(
                    'Wheelchair', bluetooth.isWheelchairConnected),
                _buildConnectionStatus('Sensors', bluetooth.isSensorConnected),
              ],
            ),
            const SizedBox(height: 30),

            // أزرار التحكم
            SizedBox(
              width: 160,
              child: _buildControlButton(
                  'FORWARD', 'F', Icons.arrow_upward, bluetooth),
            ),
            const SizedBox(height: 10),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Expanded(
                      child: _buildControlButton(
                          'LEFT', 'L', Icons.arrow_left, bluetooth,
                          padding: 10)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildControlButton(
                          'STOP', 'S', Icons.stop, bluetooth,
                          padding: 10)),
                  const SizedBox(width: 10),
                  Expanded(
                      child: _buildControlButton(
                          'RIGHT', 'R', Icons.arrow_right, bluetooth,
                          padding: 10)),
                ],
              ),
            ),
            const SizedBox(height: 10),
            SizedBox(
              width: 160,
              child: _buildControlButton(
                  'BACKWARD', 'B', Icons.arrow_downward, bluetooth),
            ),

            // بيانات البطارية الحقيقية
            const SizedBox(height: 40),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    const Text('BATTERY STATUS',
                        style: TextStyle(fontWeight: FontWeight.bold)),
                    const SizedBox(height: 10),
                    Text(bluetooth.batteryVoltage,
                        style:
                            const TextStyle(fontSize: 24, color: Colors.green)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildControlButton(
      String label, String command, IconData icon, BluetoothService bluetooth,
      {double padding = 30}) {
    return ElevatedButton.icon(
      onPressed: () => bluetooth.sendWheelchairCommand(command),
      icon: Icon(icon, size: 30),
      label:
          Text(label, style: const TextStyle(fontSize: 12)), // Scaled down text
      style: ElevatedButton.styleFrom(
        padding: EdgeInsets.symmetric(horizontal: padding, vertical: 15),
      ),
    );
  }

  Widget _buildConnectionStatus(String device, bool isConnected) {
    return Column(
      children: [
        Icon(
          isConnected ? Icons.bluetooth_connected : Icons.bluetooth_disabled,
          color: isConnected ? Colors.green : Colors.red,
          size: 40,
        ),
        Text(device),
        Text(isConnected ? 'Connected' : 'Disconnected',
            style: TextStyle(color: isConnected ? Colors.green : Colors.red)),
      ],
    );
  }
}
