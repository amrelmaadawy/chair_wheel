import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';

class ConnectionStatus extends StatelessWidget {
  const ConnectionStatus({super.key});

  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);
    
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildConnectionItem(
              'Wheelchair',
              bluetooth.isWheelchairConnected,
              Icons.directions_car,
            ),
            _buildConnectionItem(
              'Sensors',
              bluetooth.isSensorConnected,
              Icons.monitor_heart,
            ),
            _buildConnectionItem(
              'Battery',
              bluetooth.batteryVoltage != "0.0V",
              Icons.battery_full,
              value: bluetooth.batteryVoltage,
            ),
          ],
        ),
      ),
    );
  }
  
  Widget _buildConnectionItem(String label, bool isConnected, IconData icon, {String value = ''}) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: 30, color: isConnected ? Colors.blue : Colors.grey),
            if (!isConnected)
              Positioned(
                right: 0,
                top: 0,
                child: Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    color: Colors.red,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.close, size: 12, color: Colors.white),
                ),
              ),
          ],
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
        if (value.isNotEmpty)
          Text(value, style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold)),
        if (value.isEmpty)
          Text(
            isConnected ? 'Connected' : 'Disconnected',
            style: TextStyle(
              fontSize: 10,
              color: isConnected ? Colors.green : Colors.red,
            ),
          ),
      ],
    );
  }
}

// ودجت مصغر لحالة الاتصال (للشريط العلوي)
class ConnectionStatusBadge extends StatelessWidget {
  const ConnectionStatusBadge({super.key});

  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);
    int connectedDevices = (bluetooth.isWheelchairConnected ? 1 : 0) + 
                          (bluetooth.isSensorConnected ? 1 : 0);
    
    return Row(
      children: [
        Icon(
          connectedDevices == 2 ? Icons.bluetooth_connected :
          connectedDevices == 1 ? Icons.bluetooth :
          Icons.bluetooth_disabled,
          color: connectedDevices == 2 ? Colors.green :
                connectedDevices == 1 ? Colors.orange : Colors.red,
          size: 20,
        ),
        const SizedBox(width: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
          decoration: BoxDecoration(
            color: connectedDevices == 2 ? Colors.green.withValues  (alpha:0.2) :
                  connectedDevices == 1 ? Colors.orange.withValues(alpha:0.2) :
                  Colors.red.withValues(alpha:0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            '$connectedDevices/2',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: connectedDevices == 2 ? Colors.green :
                    connectedDevices == 1 ? Colors.orange : Colors.red,
            ),
          ),
        ),
      ],
    );
  }
}