import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class EcgChart extends StatelessWidget {
  final List<int> ecgData;
  
  const EcgChart({super.key, required this.ecgData});
  
  @override
  Widget build(BuildContext context) {
    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: false),
        titlesData: const FlTitlesData(show: false),
        borderData: FlBorderData(show: false),
        minX: 0,
        maxX: ecgData.isNotEmpty ? ecgData.length - 1.0 : 1.0,
        minY: 0,
        maxY: 4095,
        lineBarsData: [
          LineChartBarData(
            spots: _generateSpots(),
            isCurved: true,
            color: Colors.red,
            barWidth: 2,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(show: false),
          ),
        ],
      ),
    );
  }
  
  List<FlSpot> _generateSpots() {
    List<FlSpot> spots = [];
    for (int i = 0; i < ecgData.length; i++) {
      spots.add(FlSpot(i.toDouble(), ecgData[i].toDouble()));
    }
    return spots;
  }
}