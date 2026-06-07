import 'dart:math';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/stats_provider.dart';
import '../utils/app_colors.dart';
import '../utils/app_text_styles.dart';
import '../utils/constants.dart';
import '../widgets/stat_card_widget.dart';

class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key});

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<StatsProvider>().load();
    });
  }

  @override
  Widget build(BuildContext context) {
    final stats = context.watch<StatsProvider>();
    final deckStats = stats.deckStats();
    final needPractice = stats.decksNeedingPractice;

    return Scaffold(
      appBar: AppBar(title: const Text('My Progress')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCardWidget(
                  emoji: '🔥',
                  value: '${stats.currentStreak}',
                  label: 'Day Streak',
                  accent: AppColors.accent,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCardWidget(
                  emoji: '🎴',
                  value: '${stats.totalCardsStudied}',
                  label: 'Cards Studied',
                  accent: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: StatCardWidget(
                  emoji: '✅',
                  value: '${(stats.overallAccuracy * 100).round()}%',
                  label: 'Accuracy',
                  accent: AppColors.success,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          _sectionTitle('Weekly Activity'),
          const SizedBox(height: 12),
          _weeklyChart(stats),
          const SizedBox(height: 24),
          _sectionTitle('Per-Deck Breakdown'),
          const SizedBox(height: 12),
          if (deckStats.isEmpty)
            _emptyHint('No decks yet. Create one to see your progress.')
          else
            ...deckStats.map(_deckRow),
          if (needPractice.isNotEmpty) ...[
            const SizedBox(height: 24),
            _sectionTitle('Cards Due for Review'),
            const SizedBox(height: 12),
            ...needPractice.map(_practiceRow),
          ],
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _sectionTitle(String text) => Text(text,
      style: AppTextStyles.body(
              color: Theme.of(context).textTheme.bodyLarge?.color)
          .copyWith(fontWeight: FontWeight.w800, fontSize: 18));

  Widget _emptyHint(String text) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Text(text,
            style: AppTextStyles.body(color: AppColors.textSecondary)),
      );

  Widget _weeklyChart(StatsProvider stats) {
    final data = stats.weeklyActivity;
    final labels = stats.weekdayLabels;
    final maxVal = data.fold(0, max);
    final maxY = max(5, (maxVal * 1.25).ceil()).toDouble();

    return Container(
      height: 200,
      padding: const EdgeInsets.fromLTRB(8, 16, 16, 8),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          maxY: maxY,
          barTouchData: BarTouchData(enabled: false),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                interval: (maxY / 4).ceilToDouble(),
                getTitlesWidget: (value, meta) {
                  if (value % 1 != 0) return const SizedBox.shrink();
                  return Text('${value.toInt()}',
                      style: AppTextStyles.caption(
                          color: AppColors.textSecondary));
                },
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i < 0 || i >= labels.length) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(labels[i],
                        style: AppTextStyles.caption(
                            color: AppColors.textSecondary)),
                  );
                },
              ),
            ),
          ),
          barGroups: List.generate(data.length, (i) {
            return BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: data[i].toDouble(),
                  color: Theme.of(context).colorScheme.primary,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(6)),
                ),
              ],
            );
          }),
        ),
      ),
    );
  }

  Widget _deckRow(DeckStat stat) {
    final color = AppColors.deckColor(stat.deck.colorIndex);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border:
            Border.all(color: AppColors.textSecondary.withValues(alpha: 0.12)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(stat.deck.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.body(
                            color:
                                Theme.of(context).textTheme.bodyLarge?.color)
                        .copyWith(fontWeight: FontWeight.w700)),
              ),
              Text('${stat.mastered} mastered / ${stat.total} total',
                  style:
                      AppTextStyles.caption(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: stat.accuracy,
              minHeight: 8,
              backgroundColor: color.withValues(alpha: 0.15),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _practiceRow(DeckStat stat) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.error.withValues(alpha: 0.06),
        borderRadius: BorderRadius.circular(AppConstants.cardRadius),
        border: Border.all(color: AppColors.error.withValues(alpha: 0.3)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(stat.deck.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.body(
                        color: Theme.of(context).textTheme.bodyLarge?.color)
                    .copyWith(fontWeight: FontWeight.w600)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.error.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(AppConstants.chipRadius),
            ),
            child: Text('needs more practice',
                style: AppTextStyles.caption(color: AppColors.error)
                    .copyWith(fontWeight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
