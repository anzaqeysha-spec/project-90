import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../providers/app_providers.dart';
import '../../providers/log_store.dart';
import '../../providers/repository_providers.dart';
import '../../widgets/app_card.dart';
import '../../widgets/coach_bubble.dart';
import '../../widgets/input_sheets.dart';
import '../../widgets/primary_button.dart';
import '../../widgets/section_header.dart';

class WeightPage extends ConsumerWidget {
  const WeightPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final program = ref.watch(programProvider);
    final logs = ref.watch(logStoreProvider);
    final stats = ref.watch(programStatsProvider);
    final coach = ref.watch(coachServiceProvider);
    final day = ref.watch(currentDayProvider);

    final series = <FlSpot>[];
    final entries = logs.values.where((l) => l.weight != null).toList()
      ..sort((a, b) => a.day.compareTo(b.day));
    for (final l in entries) {
      series.add(FlSpot(l.day.toDouble(), l.weight!));
    }

    final weeklyDelta = _weeklyDelta(entries.map((e) => e.weight!).toList());
    final current = stats.currentWeight ?? program.startWeight;

    return Scaffold(
      appBar: AppBar(title: const Text('Weight')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
        children: [
          Row(
            children: [
              Expanded(
                child: _BigStat(
                  label: 'Current',
                  value: Fmt.kg(current),
                  tint: AppColors.info,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BigStat(
                  label: 'Lost',
                  value: Fmt.kg(stats.weightLost <= 0 ? 0 : stats.weightLost),
                  tint: AppColors.brand,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BigStat(
                    label: 'Start', value: Fmt.kg(program.startWeight), tint: AppColors.lightTextMuted),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _BigStat(
                    label: 'Goal', value: Fmt.kg(program.goalWeight), tint: AppColors.accent),
              ),
            ],
          ),
          const SizedBox(height: 20),
          CoachBubble(
            title: 'Insight',
            message: coach.weightInsight(
              lostTotal: stats.weightLost,
              deltaToday: ref.watch(weightDeltaTodayProvider),
              weeklyDelta: weeklyDelta,
            ),
          ),
          const SizedBox(height: 24),
          const SectionHeader('Trend'),
          AppCard(
            padding: const EdgeInsets.fromLTRB(8, 24, 18, 12),
            child: SizedBox(
              height: 220,
              child: series.length < 2
                  ? _EmptyChart(program: program)
                  : _WeightChart(series: series, program: program),
            ),
          ),
          if (series.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text('Weekly average moving ${weeklyDelta == null ? '—' : Fmt.signedKg(weeklyDelta)}',
                style: Theme.of(context).textTheme.bodySmall),
          ],
          const SizedBox(height: 24),
          PrimaryButton(
            label: "Log today's weight",
            icon: Icons.monitor_weight_rounded,
            gradient: AppColors.calmGradient,
            onPressed: () async {
              final w = await showWeightSheet(context,
                  initial: logs[day]?.weight, anchor: current);
              if (w != null) {
                ref.read(logStoreProvider.notifier).setWeight(day, w);
              }
            },
          ),
        ],
      ),
    );
  }

  double? _weeklyDelta(List<double> weights) {
    if (weights.length < 2) return null;
    final n = weights.length;
    final cut = (n - 7).clamp(0, n).toInt();
    final recent = weights.sublist(cut);
    final prior = weights.sublist(0, cut);
    if (prior.isEmpty) return weights.last - weights.first;
    final avg = (List<double> l) => l.reduce((a, b) => a + b) / l.length;
    return avg(recent) - avg(prior);
  }
}

class _WeightChart extends StatelessWidget {
  const _WeightChart({required this.series, required this.program});
  final List<FlSpot> series;
  final dynamic program;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final grid = (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    final weights = series.map((s) => s.y).toList();
    final minW = (weights.reduce((a, b) => a < b ? a : b) - 1).floorToDouble();
    final maxW = (weights.reduce((a, b) => a > b ? a : b) + 1).ceilToDouble();

    return LineChart(
      LineChartData(
        minY: minW,
        maxY: maxW,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: ((maxW - minW) / 3).clamp(0.5, 100).toDouble(),
          getDrawingHorizontalLine: (_) => FlLine(color: grid, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 38,
              getTitlesWidget: (v, meta) => Text('${v.toInt()}',
                  style: Theme.of(context).textTheme.bodySmall),
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 26,
              interval: (series.length / 4).clamp(1, 30).toDouble(),
              getTitlesWidget: (v, meta) => Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text('D${v.toInt()}',
                    style: Theme.of(context).textTheme.bodySmall),
              ),
            ),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: series,
            isCurved: true,
            preventCurveOverShooting: true,
            gradient: const LinearGradient(colors: AppColors.brandGradient),
            barWidth: 3.5,
            dotData: FlDotData(
              show: series.length <= 20,
              getDotPainter: (s, _, __, ___) => FlDotCirclePainter(
                radius: 3.5,
                color: AppColors.brand,
                strokeWidth: 2,
                strokeColor: Theme.of(context).scaffoldBackgroundColor,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  AppColors.brand.withOpacity(0.22),
                  AppColors.brand.withOpacity(0.0),
                ],
              ),
            ),
          ),
        ],
        extraLinesData: ExtraLinesData(horizontalLines: [
          HorizontalLine(
            y: (program.goalWeight as double),
            color: AppColors.accent.withOpacity(0.8),
            strokeWidth: 2,
            dashArray: [6, 6],
            label: HorizontalLineLabel(
              show: true,
              alignment: Alignment.topRight,
              style: const TextStyle(
                  color: AppColors.accent, fontWeight: FontWeight.w700, fontSize: 11),
              labelResolver: (_) => 'Goal',
            ),
          ),
        ]),
      ),
    );
  }
}

class _EmptyChart extends StatelessWidget {
  const _EmptyChart({required this.program});
  final dynamic program;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.show_chart_rounded,
              size: 44, color: Theme.of(context).dividerColor),
          const SizedBox(height: 12),
          Text('Log your weight a few days\nto see the trend line.',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium),
        ],
      ),
    );
  }
}

class _BigStat extends StatelessWidget {
  const _BigStat({required this.label, required this.value, required this.tint});
  final String label;
  final String value;
  final Color tint;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return AppCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label.toUpperCase(),
              style: t.textTheme.bodySmall!
                  .copyWith(letterSpacing: 0.8, fontWeight: FontWeight.w700, color: tint)),
          const SizedBox(height: 8),
          Text(value, style: t.textTheme.headlineMedium),
        ],
      ),
    );
  }
}
