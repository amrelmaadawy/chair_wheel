import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_blue_plus/flutter_blue_plus.dart' as fbp;
import 'package:provider/provider.dart';
import 'package:wheelchair_health_app/screens/main_control_page.dart';
import '../services/bluetooth_service.dart';

class DeviceSelectorPage extends StatefulWidget {
  const DeviceSelectorPage({super.key});

  @override
  State<DeviceSelectorPage> createState() => _DeviceSelectorPageState();
}

class _DeviceSelectorPageState extends State<DeviceSelectorPage> {
  List<fbp.ScanResult> _discoveredDevices = [];
  bool _isScanning = false;
  StreamSubscription? _scanSubscription;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _checkBluetoothAndScan());
  }

  @override
  void dispose() {
    _scanSubscription?.cancel();
    super.dispose();
  }

  Future<void> _checkBluetoothAndScan() async {
    // التحقق من حالة البلوتوث
    var adapterState = await fbp.FlutterBluePlus.adapterState.first;

    if (adapterState != fbp.BluetoothAdapterState.on) {
      // طلب تشغيل البلوتوث
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please turn on Bluetooth'),
            backgroundColor: Colors.orange,
          ),
        );
      }

      // محاولة تشغيل البلوتوث (يعمل على Android فقط)
      try {
        await fbp.FlutterBluePlus.turnOn();
      } catch (e) {
        if (kDebugMode) {
          print('Could not turn on Bluetooth: $e');
        }
      }

      // الانتظار حتى يتم تشغيل البلوتوث
      await fbp.FlutterBluePlus.adapterState
          .where((state) => state == fbp.BluetoothAdapterState.on)
          .first
          .timeout(const Duration(seconds: 10), onTimeout: () {
        return fbp.BluetoothAdapterState.off;
      });
    }

    // بدء المسح - التحقق من mounted قبل الاستدعاء
    if (mounted) {
      _startScan();
    }
  }

  void _startScan() {
    final bluetooth = Provider.of<BluetoothService>(context, listen: false);

    setState(() {
      _isScanning = true;
      _discoveredDevices.clear();
    });

    _scanSubscription = bluetooth.startDiscovery().listen(
      (result) {
        setState(() {
          final index = _discoveredDevices.indexWhere(
            (device) => device.device.remoteId == result.device.remoteId,
          );
          if (index >= 0) {
            _discoveredDevices[index] = result;
          } else {
            _discoveredDevices.add(result);
          }
        });
      },
      onDone: () {
        setState(() => _isScanning = false);
      },
    );

    Future.delayed(const Duration(seconds: 15), () {
      if (mounted) {
        _stopScan();
      }
    });
  }

  void _stopScan() {
    final bluetooth = Provider.of<BluetoothService>(context, listen: false);
    bluetooth.cancelDiscovery();
    _scanSubscription?.cancel();
    setState(() => _isScanning = false);
  }

  Future<void> _connectToDevice(fbp.BluetoothDevice device) async {
    final bluetooth = Provider.of<BluetoothService>(context, listen: false);

    if (_isScanning) _stopScan();

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
          content: Text(
              'Connecting to ${device.platformName.isNotEmpty ? device.platformName : device.remoteId}...')),
    );

    bool connected = false;
    String errorMsg = '';

    try {
      // تحديد نوع الجهاز بناءً على الاسم
      final deviceName = device.platformName.toLowerCase();
      if (deviceName.contains('wheelchair') ||
          deviceName.contains('hc-05') ||
          deviceName.contains('hc-06') ||
          deviceName.contains('hc05') ||
          deviceName.contains('hc06')) {
        connected = await bluetooth.connectToWheelchair(device);
      } else {
        connected = await bluetooth.connectToSensors(device);
      }
    } catch (e) {
      errorMsg = e.toString();
      if (kDebugMode) {
        print('Connection error: $e');
      }
    }

    if (!mounted) return;

    if (connected) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '✓ Connected to ${device.platformName.isNotEmpty ? device.platformName : device.remoteId}'),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 2),
        ),
      );
      setState(() {});
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '✗ Failed to connect${errorMsg.isNotEmpty ? ': ${errorMsg.substring(0, 50)}' : ''}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Select Bluetooth Devices'),
        actions: [
          IconButton(
            icon: _isScanning
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.bluetooth_searching),
            onPressed: _isScanning ? _stopScan : _startScan,
            tooltip: _isScanning ? 'Stop Scan' : 'Scan for Devices',
          ),
        ],
      ),
      body: ListView(
        children: [
          _buildSectionHeader(
              'Paired Devices', Icons.bluetooth_connected, Colors.blue),
          FutureBuilder<List<fbp.BluetoothDevice>>(
            future: bluetooth.getPairedDevices(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: CircularProgressIndicator(),
                  ),
                );
              }

              if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No paired devices found'),
                );
              }

              return Column(
                children: snapshot.data!
                    .map((device) => _buildDeviceTile(device, isPaired: true))
                    .toList(),
              );
            },
          ),
          const Divider(thickness: 2),
          _buildSectionHeader(
              'Available Devices', Icons.bluetooth, Colors.green),
          if (_discoveredDevices.isEmpty && !_isScanning)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  const Icon(Icons.bluetooth_disabled,
                      size: 48, color: Colors.grey),
                  const SizedBox(height: 8),
                  const Text('No devices found'),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _startScan,
                    icon: const Icon(Icons.search),
                    label: const Text('Start Scanning'),
                  ),
                ],
              ),
            ),
          if (_isScanning && _discoveredDevices.isEmpty)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Center(child: Text('Scanning...')),
            ),
          ..._discoveredDevices.map((result) => _buildDeviceTile(
                result.device,
                isPaired: false,
                rssi: result.rssi,
              )),
          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (context) => const MainControlPage()),
          );
        },
        icon: const Icon(Icons.directions_car),
        label: const Text('Go to Control'),
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      color: color.withOpacity(0.1),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 8),
          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDeviceTile(fbp.BluetoothDevice device,
      {required bool isPaired, int? rssi}) {
    final deviceName =
        device.platformName.isNotEmpty ? device.platformName : 'Unknown Device';

    return ListTile(
      leading: Icon(
        isPaired ? Icons.bluetooth_connected : Icons.bluetooth,
        color: isPaired ? Colors.blue : Colors.grey,
      ),
      title: Text(
        deviceName,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 14),
      ),
      subtitle: Text(
        '${device.remoteId.toString().substring(0, 17)}${rssi != null ? '\nSignal: $rssi dBm' : ''}',
        style: const TextStyle(fontSize: 11),
        maxLines: 2,
      ),
      trailing: SizedBox(
        width: 80,
        child: ElevatedButton(
          onPressed: () => _connectToDevice(device),
          style: ElevatedButton.styleFrom(
            backgroundColor: isPaired ? Colors.blue : null,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          ),
          child: Text(
            isPaired ? 'Connect' : 'Connect',
            style: const TextStyle(fontSize: 11),
          ),
        ),
      ),
    );
  }
}
