import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/workout_provider.dart';
import '../models/workout.dart';

class ProgressScreen extends ConsumerWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final workouts = ref.watch(workoutProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : Colors.black;
    final cardColor = isDark ? const Color(0xFF242424) : const Color(0xFFEEEEEE);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Progress'),
      ),
      body: workouts.isEmpty
          ? Center(
        child: Text(
          'Add workouts to see progress',
          style: TextStyle(color: Colors.grey, fontSize: 16),
        ),
      )
          : SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Weekly workouts bar chart
            Text(
              'Workouts This Week',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              height: 220,
              child: _WeeklyBarChart(
                workouts: workouts,
                textColor: textColor,
              ),
            ),

            const SizedBox(height: 28),

            // Total workouts per month
            Text(
              'Monthly Overview',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
              ),
              height: 220,
              child: _MonthlyLineChart(
                workouts: workouts,
                textColor: textColor,
              ),
            ),

            const SizedBox(height: 28),

            // Stats summary
            Text(
              'Summary',
              style: TextStyle(
                color: textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 16),
            _SummaryCards(workouts: workouts, cardColor: cardColor, textColor: textColor),
          ],
        ),
      ),
    );
  }
}

// Weekly Bar Chart
class _WeeklyBarChart extends StatelessWidget {
  final List<Workout> workouts;
  final Color textColor;

  const _WeeklyBarChart({required this.workouts, required this.textColor});

  @override
  Widget build(BuildContext context) {
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final now = DateTime.now();
    final weekStart = now.subtract(Duration(days: now.weekday - 1));

    // Har din ke workouts count karo
    final counts = List.generate(7, (i) {
      final day = weekStart.add(Duration(days: i));
      return workouts.where((w) {
        return w.date.year == day.year &&
            w.date.month == day.month &&
            w.date.day == day.day;
      }).length.toDouble();
    });

    final maxY = counts.reduce((a, b) => a > b ? a : b);

    return BarChart(
      BarChartData(
        maxY: maxY < 1 ? 3 : maxY + 1,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.grey.withOpacity(0.15),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, _) => Text(
                value.toInt().toString(),
                style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11),
              ),
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  days[value.toInt()],
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        ),
        barGroups: List.generate(7, (i) {
          final isToday = i == now.weekday - 1;
          return BarChartGroupData(
            x: i,
            barRods: [
              BarChartRodData(
                toY: counts[i] == 0 ? 0.05 : counts[i],
                color: isToday
                    ? const Color(0xFFE8FA5B)
                    : const Color(0xFFE8FA5B).withOpacity(0.35),
                width: 20,
                borderRadius: BorderRadius.circular(6),
              ),
            ],
          );
        }),
      ),
    );
  }
}

// Monthly Line Chart
class _MonthlyLineChart extends StatelessWidget {
  final List<Workout> workouts;
  final Color textColor;

  const _MonthlyLineChart({required this.workouts, required this.textColor});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

    // Last 6 months ka data
    final spots = <FlSpot>[];
    for (int i = 5; i >= 0; i--) {
      final month = DateTime(now.year, now.month - i, 1);
      final count = workouts.where((w) =>
      w.date.year == month.year && w.date.month == month.month
      ).length.toDouble();
      spots.add(FlSpot((5 - i).toDouble(), count));
    }

    final last6Months = List.generate(6, (i) {
      final month = DateTime(now.year, now.month - (5 - i), 1);
      return months[month.month - 1];
    });

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (_) => FlLine(
            color: Colors.grey.withOpacity(0.15),
            strokeWidth: 1,
          ),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 24,
              getTitlesWidget: (value, _) => Text(
                value.toInt().toString(),
                style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 11),
              ),
            ),
          ),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              getTitlesWidget: (value, _) => Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  last6Months[value.toInt()],
                  style: TextStyle(
                    color: textColor.withOpacity(0.6),
                    fontSize: 11,
                  ),
                ),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: const Color(0xFFE8FA5B),
            barWidth: 2.5,
            dotData: FlDotData(
              show: true,
              getDotPainter: (_, __, ___, ____) => FlDotCirclePainter(
                radius: 4,
                color: const Color(0xFFE8FA5B),
                strokeWidth: 0,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: const Color(0xFFE8FA5B).withOpacity(0.08),
            ),
          ),
        ],
      ),
    );
  }
}

// Summary Cards
class _SummaryCards extends StatelessWidget {
  final List<Workout> workouts;
  final Color cardColor;
  final Color textColor;

  const _SummaryCards({
    required this.workouts,
    required this.cardColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    final totalExercises = workouts.fold(0, (sum, w) => sum + w.exercises.length);
    final avgExercises = workouts.isEmpty
        ? 0
        : (totalExercises / workouts.length).round();

    // Most done exercise
    final exerciseCount = <String, int>{};
    for (final w in workouts) {
      for (final e in w.exercises) {
        exerciseCount[e.name] = (exerciseCount[e.name] ?? 0) + 1;
      }
    }
    final topExercise = exerciseCount.isEmpty
        ? 'None'
        : exerciseCount.entries
        .reduce((a, b) => a.value > b.value ? a : b)
        .key;

    return Column(
      children: [
        Row(
          children: [
            _SummaryTile(
              title: 'Avg Exercises\nper Workout',
              value: '$avgExercises',
              cardColor: cardColor,
              textColor: textColor,
            ),
            const SizedBox(width: 12),
            _SummaryTile(
              title: 'Total\nExercises Done',
              value: '$totalExercises',
              cardColor: cardColor,
              textColor: textColor,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Most Done Exercise',
                  style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 12)),
              const SizedBox(height: 6),
              Text(
                topExercise,
                style: const TextStyle(
                  color: Color(0xFFE8FA5B),
                  fontSize: 22,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SummaryTile extends StatelessWidget {
  final String title;
  final String value;
  final Color cardColor;
  final Color textColor;

  const _SummaryTile({
    required this.title,
    required this.value,
    required this.cardColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Color(0xFFE8FA5B),
                fontSize: 28,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(title,
                style: TextStyle(color: textColor.withOpacity(0.5), fontSize: 12)),
          ],
        ),
      ),
    );
  }
}