import 'package:flutter/material.dart';

class VitalSignsCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color color;
  final double minValue;
  final double maxValue;
  final double currentValue;
  
  const VitalSignsCard({super.key, 
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.color,
    required this.minValue,
    required this.maxValue,
    required this.currentValue,
  });
  
  @override
  Widget build(BuildContext context) {
    double percentage = ((currentValue - minValue) / (maxValue - minValue)).clamp(0.0, 1.0);
    Color statusColor = _getStatusColor(percentage);
    
    return Card(
      elevation: 3,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
                Icon(icon, color: color),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(value, style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold)),
                const SizedBox(width: 4),
                Text(unit, style: const TextStyle(fontSize: 16, color: Colors.grey)),
              ],
            ),
            const SizedBox(height: 10),
            LinearProgressIndicator(
              value: percentage,
              backgroundColor: Colors.grey[200],
              color: statusColor,
            ),
            const SizedBox(height: 5),
            Text(
              _getStatusText(percentage),
              style: TextStyle(color: statusColor, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getStatusColor(double percentage) {
    if (percentage < 0.3 || percentage > 0.9) return Colors.red;
    if (percentage < 0.4 || percentage > 0.8) return Colors.orange;
    return Colors.green;
  }
  
  String _getStatusText(double percentage) {
    if (percentage < 0.3) return 'LOW';
    if (percentage > 0.9) return 'HIGH';
    if (percentage < 0.4) return 'BELOW NORMAL';
    if (percentage > 0.8) return 'ABOVE NORMAL';
    return 'NORMAL';
  }
}