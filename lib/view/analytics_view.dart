import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

import '../../models/task.dart';

class AnalyticsView extends StatelessWidget {
  final List<Task> tasks;

  const AnalyticsView({Key? key, required this.tasks}) : super(key: key);

  int get totalTasks => tasks.length;

  int get completedTasks => tasks.where((t) => t.isCompleted).length;

  int get pendingTasks => totalTasks - completedTasks;

  Map<TaskPriority, int> get priorityCounts {
    final Map<TaskPriority, int> counts = {
      TaskPriority.low: 0,
      TaskPriority.medium: 0,
      TaskPriority.high: 0,
    };
    for (var task in tasks) {
      counts[task.priority] = counts[task.priority]! + 1;
    }
    return counts;
  }

  Map<DateTime, int> get tasksCompletedByDate {
    final Map<DateTime, int> data = {};
    for (var task in tasks.where((t) => t.isCompleted)) {
      final date = DateTime(task.createdAtDate.year, task.createdAtDate.month, task.createdAtDate.day);
      data[date] = (data[date] ?? 0) + 1;
    }
    return data;
  }

  List<FlSpot> get chartSpots {
    final sortedDates = tasksCompletedByDate.keys.toList()..sort();
    List<FlSpot> spots = [];
    for (int i = 0; i < sortedDates.length; i++) {
      spots.add(FlSpot(i.toDouble(), tasksCompletedByDate[sortedDates[i]]!.toDouble()));
    }
    return spots;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final priorityData = priorityCounts;

    return Scaffold(
      backgroundColor: const Color(0xFF121026),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2A2753),
        centerTitle: true,
        elevation: 3,
        title: const Text(
          'Productivity Analytics',
          style: TextStyle(
            color: Colors.cyanAccent,
            fontWeight: FontWeight.bold,
            shadows: [
              Shadow(color: Colors.cyanAccent, blurRadius: 6),
            ],
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatCard(theme, 'Total Tasks', totalTasks.toString()),
            const SizedBox(height: 14),
            _buildStatCard(theme, 'Completed Tasks', completedTasks.toString()),
            const SizedBox(height: 14),
            _buildStatCard(theme, 'Pending Tasks', pendingTasks.toString()),
            const SizedBox(height: 32),
            Text(
              'Tasks by Priority:',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.cyanAccent,
                shadows: [
                  const Shadow(color: Colors.cyanAccent, blurRadius: 10),
                ],
              ),
            ),
            const SizedBox(height: 18),
            Card(
              color: const Color(0xFF252547),
              elevation: 10,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              shadowColor: Colors.deepPurpleAccent.withOpacity(0.6),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 22, horizontal: 28),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: TaskPriority.values.map((p) {
                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          p.toString().split('.').last.toUpperCase(),
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: _priorityColor(p),
                            shadows: [
                              Shadow(
                                color: _priorityColor(p).withOpacity(0.7),
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          priorityData[p].toString(),
                          style: theme.textTheme.titleLarge?.copyWith(
                            fontWeight: FontWeight.w700,
                            color: Colors.cyanAccent,
                            shadows: const [
                              Shadow(color: Colors.cyanAccent, blurRadius: 6),
                            ],
                          ),
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 32),
            Expanded(
              child: Card(
                color: const Color(0xFF252547),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                elevation: 12,
                shadowColor: Colors.deepPurpleAccent.withOpacity(0.8),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: tasksCompletedByDate.isEmpty
                      ? Center(
                          child: Text(
                            'No completed task data',
                            style: theme.textTheme.bodyLarge?.copyWith(
                              color: Colors.cyanAccent.withOpacity(0.6),
                              fontStyle: FontStyle.italic,
                              shadows: const [
                                Shadow(color: Colors.cyanAccent, blurRadius: 8),
                              ],
                            ),
                          ),
                        )
                      : LineChart(
                          LineChartData(
                            minX: 0,
                            maxX: chartSpots.isNotEmpty ? chartSpots.length - 1 : 0,
                            minY: 0,
                            maxY: tasksCompletedByDate.values.fold<int>(0, (prev, e) => e > prev ? e : prev).toDouble(),
                            titlesData: FlTitlesData(show: false),
                            gridData: FlGridData(
                              show: true,
                              drawVerticalLine: true,
                              getDrawingHorizontalLine: (_) => FlLine(
                                color: Colors.cyanAccent.withOpacity(0.15),
                                strokeWidth: 1,
                              ),
                              getDrawingVerticalLine: (_) => FlLine(
                                color: Colors.cyanAccent.withOpacity(0.15),
                                strokeWidth: 1,
                              ),
                            ),
                            borderData: FlBorderData(
                              show: true,
                              border: Border.all(color: Colors.cyanAccent.withOpacity(0.3), width: 1),
                            ),
                            lineBarsData: [
                              LineChartBarData(
                                spots: chartSpots,
                                isCurved: true,
                                barWidth: 4,
                                color: Colors.cyanAccent,
                                dotData: FlDotData(show: true),
                                belowBarData: BarAreaData(
                                  show: true,
                                  color: Colors.cyanAccent.withOpacity(0.3),
                                ),
                                shadow: Shadow(
                                  color: Colors.cyanAccent.withOpacity(0.7),
                                  blurRadius: 10,
                                ),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(ThemeData theme, String label, String value) {
    return Card(
      color: const Color(0xFF252547),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      shadowColor: Colors.deepPurpleAccent.withOpacity(0.6),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 28),
        child: Row(
          children: [
            Text(
              '$label:',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: Colors.cyanAccent,
                shadows: const [
                  Shadow(color: Colors.cyanAccent, blurRadius: 5),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Text(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
                color: Colors.cyanAccent,
                shadows: const [
                  Shadow(color: Colors.cyanAccent, blurRadius: 6),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _priorityColor(TaskPriority p) {
    switch (p) {
      case TaskPriority.high:
        return Colors.redAccent.shade400;
      case TaskPriority.medium:
        return Colors.orangeAccent.shade400;
      case TaskPriority.low:
        return Colors.lightGreenAccent.shade400;
    }
  }
}
