import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import '../services/bluetooth_service.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({super.key});

  @override
  ReportPageState createState() => ReportPageState();
}

class ReportPageState extends State<ReportPage> {
  DateTime _selectedDate = DateTime.now();
  List<Map<String, dynamic>> _dailyReports = [];
  
  @override
  void initState() {
    super.initState();
    _loadSampleData();
  }
  
  void _loadSampleData() {
    // بيانات حقيقية ستحل محلها البيانات من قاعدة البيانات
    _dailyReports = [
      {
        'time': '08:00 AM',
        'heartRate': 72,
        'oxygen': 98.2,
        'temperature': 36.6,
      },
      {
        'time': '12:00 PM',
        'heartRate': 75,
        'oxygen': 97.8,
        'temperature': 36.8,
      },
      {
        'time': '04:00 PM',
        'heartRate': 78,
        'oxygen': 98.0,
        'temperature': 37.0,
      },
      {
        'time': '08:00 PM',
        'heartRate': 70,
        'oxygen': 98.5,
        'temperature': 36.7,
      },
    ];
  }
  
  @override
  Widget build(BuildContext context) {
    final bluetooth = Provider.of<BluetoothService>(context);
    
    return Scaffold(
      appBar: AppBar(title: const Text('Daily Reports')),
      body: Column(
        children: [
          // ✅ تاريخ التقرير
          Card(
            margin: const EdgeInsets.all(16),
            child: ListTile(
              leading: const Icon(Icons.calendar_today),
              title: const Text('Report Date'),
              subtitle: Text(DateFormat('yyyy-MM-dd').format(_selectedDate)),
              trailing: IconButton(
                icon: const Icon(Icons.date_range),
                onPressed: () => _selectDate(context),
              ),
            ),
          ),
          
          // ✅ ملخص اليوم
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _buildSummaryCard('AVG HR', '75', 'BPM', Icons.favorite, Colors.red),
                const SizedBox(width: 10),
                _buildSummaryCard('AVG SPO2', '98.1', '%', Icons.air, Colors.blue),
                const SizedBox(width: 10),
                _buildSummaryCard('AVG TEMP', '36.8', '°C', Icons.thermostat, Colors.orange),
              ],
            ),
          ),
          
          // ✅ جدول القياسات
          Expanded(
            child: ListView.builder(
              itemCount: _dailyReports.length,
              itemBuilder: (context, index) {
                final report = _dailyReports[index];
                return Card(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: _getStatusColor(report['heartRate']),
                      child: Text('${index + 1}'),
                    ),
                    title: Text('Time: ${report['time']}'),
                    subtitle: Text('HR: ${report['heartRate']} | O2: ${report['oxygen']}% | Temp: ${report['temperature']}°C'),
                    trailing: IconButton(
                      icon: const Icon(Icons.visibility),
                      onPressed: () => _showDetails(report),
                    ),
                  ),
                );
              },
            ),
          ),
          
          // ✅ أزرار التقرير
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _generatePDF(),
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Export PDF'),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _shareReport(),
                    icon: const Icon(Icons.share),
                    label: const Text('Share'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildSummaryCard(String title, String value, String unit, IconData icon, Color color) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
              const SizedBox(height: 5),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                  const SizedBox(width: 2),
                  Text(unit, style: const TextStyle(fontSize: 12)),
                ],
              ),
              const SizedBox(height: 5),
              Icon(icon, color: color, size: 20),
            ],
          ),
        ),
      ),
    );
  }
  
  Color _getStatusColor(int heartRate) {
    if (heartRate < 60) return Colors.blue;
    if (heartRate > 100) return Colors.red;
    return Colors.green;
  }
  
  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime.now(),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() => _selectedDate = picked);
    }
  }
  
  void _showDetails(Map<String, dynamic> report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Detailed Report'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Time: ${report['time']}'),
            Text('Heart Rate: ${report['heartRate']} BPM'),
            Text('Oxygen: ${report['oxygen']}%'),
            Text('Temperature: ${report['temperature']}°C'),
            const SizedBox(height: 10),
            Text('Status: ${_getStatusText(report['heartRate'])}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
  
  String _getStatusText(int heartRate) {
    if (heartRate < 60) return 'Low';
    if (heartRate > 100) return 'High';
    return 'Normal';
  }
  
  void _generatePDF() {
    // ستضيف مكتبة pdf هنا
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('PDF export will be implemented')),
    );
  }
  
  void _shareReport() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Share feature will be implemented')),
    );
  }
}