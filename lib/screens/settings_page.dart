import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  SettingsPageState createState() => SettingsPageState();
}

class SettingsPageState extends State<SettingsPage> {
  bool _notificationsEnabled = true;
  bool _darkMode = false;
  double _alarmThresholdHR = 120;
  double _alarmThresholdO2 = 94;
  
  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        children: [
          // ✅ اتصال البلوتوث
          _buildSectionTitle('Bluetooth Connections'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.bluetooth, color: Colors.blue),
                  title: const Text('Wheelchair Controller'),
                  subtitle: Text(bluetooth.isWheelchairConnected ? 'Connected' : 'Disconnected'),
                  trailing: Switch(
                    value: bluetooth.isWheelchairConnected,
                    onChanged: (value) {
                      // إعادة الاتصال أو الفصل
                    },
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.monitor_heart, color: Colors.red),
                  title: const Text('Health Sensors'),
                  subtitle: Text(bluetooth.isSensorConnected ? 'Connected' : 'Disconnected'),
                  trailing: Switch(
                    value: bluetooth.isSensorConnected,
                    onChanged: (value) {
                      // إعادة الاتصال أو الفصل
                    },
                  ),
                ),
              ],
            ),
          ),
          
          // ✅ إعدادات الإنذار
          _buildSectionTitle('Alarm Settings'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Enable Alarms'),
                  value: _notificationsEnabled,
                  onChanged: (value) => setState(() => _notificationsEnabled = value),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Heart Rate Threshold'),
                  subtitle: Slider(
                    value: _alarmThresholdHR,
                    min: 100,
                    max: 150,
                    divisions: 10,
                    label: '${_alarmThresholdHR.toInt()} BPM',
                    onChanged: (value) => setState(() => _alarmThresholdHR = value),
                  ),
                  trailing: Text('${_alarmThresholdHR.toInt()} BPM'),
                ),
                const Divider(),
                ListTile(
                  title: const Text('Oxygen Threshold'),
                  subtitle: Slider(
                    value: _alarmThresholdO2,
                    min: 85,
                    max: 95,
                    divisions: 10,
                    label: '${_alarmThresholdO2.toInt()}%',
                    onChanged: (value) => setState(() => _alarmThresholdO2 = value),
                  ),
                  trailing: Text('${_alarmThresholdO2.toInt()}%'),
                ),
              ],
            ),
          ),
          
          // ✅ إعدادات الواجهة
          _buildSectionTitle('Display Settings'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SwitchListTile(
              title: const Text('Dark Mode'),
              value: _darkMode,
              onChanged: (value) => setState(() => _darkMode = value),
            ),
          ),
          
          // ✅ معلومات التطبيق
          _buildSectionTitle('About'),
          Card(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                const ListTile(
                  leading: Icon(Icons.info),
                  title: Text('App Version'),
                  subtitle: Text('1.0.0'),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.phone),
                  title: const Text('Contact Support'),
                  onTap: () => _contactSupport(),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.bug_report),
                  title: const Text('Report Bug'),
                  onTap: () => _reportBug(),
                ),
              ],
            ),
          ),
          
          // ✅ أزرار التحكم
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                ElevatedButton.icon(
                  onPressed: () => _resetToDefaults(),
                  icon: const Icon(Icons.restore),
                  label: const Text('Reset to Defaults'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => _disconnectAll(bluetooth),
                  icon: const Icon(Icons.bluetooth_disabled),
                  label: const Text('Disconnect All Devices'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
      child: Text(
        title,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.blue),
      ),
    );
  }
  
  void _contactSupport() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Contact Support'),
        content: const Text('Email: support@wheelchair-app.com\nPhone: +20 100 000 0000'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  void _reportBug() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Report Bug'),
        content: const TextField(
          decoration: InputDecoration(
            hintText: 'Describe the issue...',
            border: OutlineInputBorder(),
          ),
          maxLines: 5,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Bug report submitted')),
              );
            },
            child: const Text('Submit'),
          ),
        ],
      ),
    );
  }
  
  void _resetToDefaults() {
    setState(() {
      _notificationsEnabled = true;
      _alarmThresholdHR = 120;
      _alarmThresholdO2 = 94;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Settings reset to defaults')),
    );
  }
  
  void _disconnectAll(BluetoothService bluetooth) {
    // ستضيف وظيفة الفصل هنا
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('All devices disconnected')),
    );
  }
}