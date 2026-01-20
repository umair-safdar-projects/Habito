import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:fl_chart/fl_chart.dart';
import '../controller/report_controller.dart';
import '../../../widgets/glassmorphic_container.dart';
import '../../../widgets/monthly_heatmap.dart';
import '../../../utils/theme_data.dart';

class ReportsTab extends GetView<ReportController> {
  const ReportsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Weekly Progress', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),

          // Weekly Bar Chart
          SizedBox(
            height: 200,
            child: GlassmorphicContainer(
              padding: const EdgeInsets.all(20),
              child: Obx(() {
                // Read the list to trigger reactivity
                final _ = controller.habitController.completions.length;
                return BarChart(
                  BarChartData(
                    alignment: BarChartAlignment.spaceAround,
                    maxY: (controller.totalHabits > 0 ? controller.totalHabits : 5).toDouble(),
                    barGroups: _getWeeklyBarGroups(theme),
                    titlesData: FlTitlesData(
                      leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          getTitlesWidget: (value, meta) {
                            const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            return Text(days[value.toInt()], style: theme.textTheme.bodySmall);
                          },
                        ),
                      ),
                    ),
                    gridData: const FlGridData(show: false),
                    borderData: FlBorderData(show: false),
                  ),
                );
              }),
            ),
          ),

          const SizedBox(height: 32),
          Text('Monthly Overview', style: theme.textTheme.titleLarge),
          const SizedBox(height: 16),

          Obx(() => GlassmorphicContainer(
            padding: const EdgeInsets.all(20),
            child: MonthlyHeatmap(
              month: DateTime.now(),
              data: controller.getMonthlyHeatmapData(DateTime.now()),
              maxCompletions: controller.totalHabits > 0 ? controller.totalHabits : 5,
            ),
          )),

          const SizedBox(height: 32),

          // Reactive Statistics Cards
          Obx(() {
            // Read to subscribe
            final _ = controller.habitController.completions.length;
            return Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    context,
                    title: 'Longest Streak',
                    value: '${controller.longestStreak} days',
                    icon: Icons.local_fire_department_rounded,
                    color: AppTheme.accentOrange,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildStatCard(
                    context,
                    title: 'Completion Rate',
                    value: '${controller.getCompletionRate().toStringAsFixed(0)}%',
                    icon: Icons.pie_chart_rounded,
                    color: AppTheme.accentPurple,
                  ),
                ),
              ],
            );
          }),
          const SizedBox(height: 100),
        ],
      ),
    );
  }

  List<BarChartGroupData> _getWeeklyBarGroups(ThemeData theme) {
    final data = controller.getWeeklyProgressData();
    final days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

    return List.generate(7, (index) {
      final value = data[days[index]] ?? 0.0;
      return BarChartGroupData(
        x: index,
        barRods: [
          BarChartRodData(
            toY: value,
            color: theme.colorScheme.secondary,
            width: 16,
            borderRadius: BorderRadius.circular(4),
            backDrawRodData: BackgroundBarChartRodData(
              show: true,
              toY: (controller.totalHabits > 0 ? controller.totalHabits : 5).toDouble(),
              color: theme.colorScheme.onSurface.withOpacity(0.08), // Darkened for visibility
            ),
          ),
        ],
      );
    });
  }

  Widget _buildStatCard(BuildContext context, {required String title, required String value, required IconData icon, required Color color}) {
    final theme = Theme.of(context);
    return GlassmorphicContainer(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 24),
          const SizedBox(height: 12),
          Text(value, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(title, style: theme.textTheme.bodySmall?.copyWith(color: theme.textTheme.bodySmall?.color?.withOpacity(0.6))),
        ],
      ),
    );
  }
}