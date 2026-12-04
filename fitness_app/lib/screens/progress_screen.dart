import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProgressScreen extends StatefulWidget {
  const ProgressScreen({super.key});

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  List<FlSpot> spots = [];

  @override
  void initState() {
    super.initState();
    loadProgressData();
  }

  Future<void> loadProgressData() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> progressList = prefs.getStringList('progressData') ?? [];

    List<FlSpot> loadedSpots = [];
    for (int i = 0; i < progressList.length; i++) {
      final parts = progressList[i].split(',');
      if (parts.length == 2) {
        final value = double.tryParse(parts[1]) ?? 0;
        loadedSpots.add(FlSpot(i.toDouble(), value));
      }
    }

    setState(() {
      spots = loadedSpots;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Progress Chart")),
      body: spots.isEmpty
          ? const Center(child: Text("No progress yet."))
          : Padding(
              padding: const EdgeInsets.all(16.0),
              child: LineChart(
                LineChartData(
                  lineBarsData: [
                    LineChartBarData(
                      spots: spots,
                      isCurved: true,
                      color: Colors.blue,
                      barWidth: 3,
                      dotData: FlDotData(show: true),
                    ),
                  ],
                  titlesData: FlTitlesData(
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(showTitles: true),
                    ),
                  ),
                  borderData: FlBorderData(show: true),
                ),
              ),
            ),
    );
  }
}
