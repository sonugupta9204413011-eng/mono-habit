import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/habit.dart';
import '../models/habit_stats.dart';
import '../state/habit_controller.dart';
import '../theme/mono_theme.dart';
import '../widgets/milestone_badge.dart';
import '../widgets/mono_charts.dart';
import 'habit_detail_screen.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  int _rangeDays = 7;

  @override
  Widget build(BuildContext context) {
    final controller = HabitScope.of(context);
    final habits = controller.allHabits;
    final active = controller.activeHabits;
    final today = dateOnly(DateTime.now());

    // Aggregate metrics
    int totalLogs = 0;
    int maxBestStreak = 0;
    double sumRates = 0;
    for (final h in active) {
      totalLogs += HabitStats.totalCompletions(h);
      final b = HabitStats.bestStreak(h);
      if (b > maxBestStreak) maxBestStreak = b;
      sumRates += HabitStats.completionRate(h, days: _rangeDays);
    }
    final avgRate = active.isEmpty ? 0.0 : sumRates / active.length;
    final perfectDays = HabitStats.perfectDaysCount(habits, lookback: _rangeDays);

    // Bar chart data
    final barData = <MonoBarDatum>[];
    if (_rangeDays == 7) {
      for (int i = 6; i >= 0; i--) {
        final d = today.subtract(Duration(days: i));
        barData.add(
          MonoBarDatum(
            label: DateFormat('E').format(d).substring(0, 1),
            value: HabitStats.overallCompletionForDay(habits, d),
          ),
        );
      }
    } else {
      final buckets = _rangeDays == 30 ? 6 : 9;
      final bucketSize = _rangeDays ~/ buckets;
      for (int b = buckets - 1; b >= 0; b--) {
        double sum = 0;
        for (int k = 0; k < bucketSize; k++) {
          final d = today.subtract(Duration(days: b * bucketSize + k));
          sum += HabitStats.overallCompletionForDay(habits, d);
        }
        final labelDate = today.subtract(Duration(days: b * bucketSize));
        barData.add(
          MonoBarDatum(
            label: '${labelDate.month}/${labelDate.day}',
            value: sum / bucketSize,
          ),
        );
      }
    }

    // Trend chart data (14 points rolling)
    final trendValues = <double>[];
    const trendPoints = 14;
    for (int i = trendPoints - 1; i >= 0; i--) {
      final d = today.subtract(Duration(days: i));
      trendValues.add(HabitStats.overallCompletionForDay(habits, d));
    }

    // Leaderboard sorted by range completion rate
    final ranked = [...active]..sort(
        (a, b) => HabitStats.completionRate(b, days: _rangeDays)
            .compareTo(HabitStats.completionRate(a, days: _rangeDays)),
      );

    final milestones = HabitStats.buildMilestones(habits);
    final unlockedCount = milestones.where((m) => m.unlocked).length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Text('INSIGHTS', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  'Analytics',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  style: SegmentedButton.styleFrom(
                    visualDensity: VisualDensity.compact,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  segments: const [
                    ButtonSegment(value: 7, label: Text('7D')),
                    ButtonSegment(value: 30, label: Text('30D')),
                    ButtonSegment(value: 90, label: Text('90D')),
                  ],
                  selected: {_rangeDays},
                  onSelectionChanged: (s) =>
                      setState(() => _rangeDays = s.first),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // 2x2 Key Stats Grid
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              childAspectRatio: 1.55,
              children: [
                _StatCard(
                  label: 'COMPLETION RATE',
                  value: '${(avgRate * 100).round()}%',
                  subtitle: 'Last $_rangeDays days',
                ),
                _StatCard(
                  label: 'BEST STREAK',
                  value: '${maxBestStreak}d',
                  subtitle: 'Longest active run',
                ),
                _StatCard(
                  label: 'TOTAL LOGS',
                  value: '$totalLogs',
                  subtitle: 'All-time completions',
                ),
                _StatCard(
                  label: 'PERFECT DAYS',
                  value: '$perfectDays',
                  subtitle: '100% completion',
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Bar chart card
            _SectionCard(
              title: _rangeDays == 7 ? 'Weekly overview' : '$_rangeDays-day cadence',
              subtitle: 'Daily completion rate',
              child: MonoBarChart(data: barData, height: 152),
            ),

            const SizedBox(height: 14),

            // Trend line card
            _SectionCard(
              title: 'Consistency trend',
              subtitle: 'Rolling 14-day momentum',
              child: MonoTrendChart(values: trendValues, height: 120),
            ),

            const SizedBox(height: 22),

            // Habit breakdown
            Text(
              'HABIT BREAKDOWN',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 10),
            if (ranked.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.monoSurface,
                  borderRadius: BorderRadius.circular(MonoRadius.lg),
                  border: Border.all(color: context.monoBorder),
                ),
                child: Text(
                  'Create habits to see detailed analytics.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              Container(
                decoration: BoxDecoration(
                  color: context.monoSurfaceElevated,
                  borderRadius: BorderRadius.circular(MonoRadius.xl),
                  border: Border.all(color: context.monoBorder),
                ),
                child: Column(
                  children: [
                    for (int i = 0; i < ranked.length; i++) ...[
                      if (i > 0) const Divider(),
                      _HabitBreakdownTile(
                        habit: ranked[i],
                        rate: HabitStats.completionRate(
                          ranked[i],
                          days: _rangeDays,
                        ),
                        streak: HabitStats.currentStreak(ranked[i]),
                        onTap: () {
                          Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  HabitDetailScreen(habitId: ranked[i].id),
                            ),
                          );
                        },
                      ),
                    ],
                  ],
                ),
              ),

            const SizedBox(height: 26),

            // Achievements / Milestones
            Row(
              children: [
                Text(
                  'MILESTONES',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const Spacer(),
                Text(
                  '$unlockedCount / ${milestones.length} unlocked',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 10,
                mainAxisSpacing: 10,
                childAspectRatio: 1.18,
              ),
              itemCount: milestones.length,
              itemBuilder: (context, index) =>
                  MilestoneBadge(milestone: milestones[index]),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.subtitle,
  });

  final String label;
  final String value;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: context.monoSurface,
        borderRadius: BorderRadius.circular(MonoRadius.lg),
        border: Border.all(color: context.monoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          Text(
            value,
            style: Theme.of(context).textTheme.displaySmall?.copyWith(
                  fontSize: 28,
                ),
          ),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: context.monoSurfaceElevated,
        borderRadius: BorderRadius.circular(MonoRadius.xl),
        border: Border.all(color: context.monoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 2),
          Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 18),
          child,
        ],
      ),
    );
  }
}

class _HabitBreakdownTile extends StatelessWidget {
  const _HabitBreakdownTile({
    required this.habit,
    required this.rate,
    required this.streak,
    required this.onTap,
  });

  final Habit habit;
  final double rate;
  final int streak;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MonoRadius.lg),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
        child: Column(
          children: [
            Row(
              children: [
                Icon(habit.icon, size: 19, color: context.monoInk),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    habit.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Text(
                  '${streak}d  ·  ',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${(rate * 100).round()}%',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(MonoRadius.pill),
              child: LinearProgressIndicator(
                value: rate,
                minHeight: 5,
                backgroundColor: context.monoSurfaceMuted,
                valueColor: AlwaysStoppedAnimation(context.monoInk),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
