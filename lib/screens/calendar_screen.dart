import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/habit.dart';
import '../models/habit_stats.dart';
import '../state/habit_controller.dart';
import '../theme/mono_theme.dart';
import 'habit_detail_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _visibleMonth;
  late DateTime _pickedDay;

  @override
  void initState() {
    super.initState();
    final now = dateOnly(DateTime.now());
    _visibleMonth = DateTime(now.year, now.month, 1);
    _pickedDay = now;
  }

  void _shiftMonth(int delta) {
    setState(() {
      _visibleMonth = DateTime(_visibleMonth.year, _visibleMonth.month + delta, 1);
    });
  }

  @override
  Widget build(BuildContext context) {
    final controller = HabitScope.of(context);
    final startMonday = controller.settings.weekStartsOnMonday;
    final today = dateOnly(DateTime.now());

    final daysInMonth =
        DateUtils.getDaysInMonth(_visibleMonth.year, _visibleMonth.month);
    final firstWeekday = _visibleMonth.weekday; // 1=Mon..7=Sun
    final leadingBlanks = startMonday ? (firstWeekday - 1) : (firstWeekday % 7);

    final dayLabels = startMonday
        ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    final (pickedDone, pickedTotal) =
        HabitStats.countsForDay(controller.allHabits, _pickedDay);
    final pickedHabits = controller.habitsForDate(_pickedDay);

    int monthPerfectDays = 0;
    double monthSum = 0;
    for (int d = 1; d <= daysInMonth; d++) {
      final date = DateTime(_visibleMonth.year, _visibleMonth.month, d);
      if (date.isAfter(today)) continue;
      final r = HabitStats.overallCompletionForDay(controller.allHabits, date);
      monthSum += r;
      if (r >= 0.99) monthPerfectDays++;
    }
    final elapsedDays = _visibleMonth.year == today.year &&
            _visibleMonth.month == today.month
        ? today.day
        : _visibleMonth.isAfter(today)
            ? 0
            : daysInMonth;
    final monthAvg = elapsedDays > 0 ? (monthSum / elapsedDays) : 0.0;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Text(
              'HISTORY',
              style: Theme.of(context).textTheme.labelMedium,
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                Text(
                  DateFormat('MMMM yyyy').format(_visibleMonth),
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Spacer(),
                IconButton.outlined(
                  onPressed: () => _shiftMonth(-1),
                  icon: const Icon(Icons.chevron_left_rounded, size: 20),
                  constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                  padding: EdgeInsets.zero,
                  tooltip: 'Previous month',
                ),
                const SizedBox(width: 8),
                IconButton.outlined(
                  onPressed: () => _shiftMonth(1),
                  icon: const Icon(Icons.chevron_right_rounded, size: 20),
                  constraints: const BoxConstraints.tightFor(width: 38, height: 38),
                  padding: EdgeInsets.zero,
                  tooltip: 'Next month',
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Monthly summary row
            Row(
              children: [
                Expanded(
                  child: _CompactSummary(
                    label: 'AVG RATE',
                    value: '${(monthAvg * 100).round()}%',
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _CompactSummary(
                    label: 'PERFECT DAYS',
                    value: '$monthPerfectDays',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Calendar card
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: context.monoSurface,
                borderRadius: BorderRadius.circular(MonoRadius.xl),
                border: Border.all(color: context.monoBorder),
              ),
              child: Column(
                children: [
                  Row(
                    children: dayLabels
                        .map(
                          (l) => Expanded(
                            child: Center(
                              child: Text(
                                l,
                                style: Theme.of(context).textTheme.labelSmall,
                              ),
                            ),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 10),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 7,
                      mainAxisSpacing: 6,
                      crossAxisSpacing: 6,
                    ),
                    itemCount: leadingBlanks + daysInMonth,
                    itemBuilder: (context, index) {
                      if (index < leadingBlanks) {
                        return const SizedBox.shrink();
                      }
                      final dayNum = index - leadingBlanks + 1;
                      final date = DateTime(
                        _visibleMonth.year,
                        _visibleMonth.month,
                        dayNum,
                      );
                      final isFuture = date.isAfter(today);
                      final isSelected = date == _pickedDay;
                      final isToday = date == today;
                      final ratio = isFuture
                          ? 0.0
                          : HabitStats.overallCompletionForDay(
                              controller.allHabits,
                              date,
                            );

                      Color bg;
                      Color fg;
                      if (isSelected) {
                        bg = context.monoInk;
                        fg = context.monoBg;
                      } else if (ratio >= 0.99) {
                        bg = context.monoInk.withValues(alpha: 0.85);
                        fg = context.monoBg;
                      } else if (ratio > 0) {
                        bg = context.monoInk.withValues(alpha: 0.12 + ratio * 0.45);
                        fg = ratio > 0.65 ? context.monoBg : context.monoInk;
                      } else {
                        bg = context.monoSurfaceElevated;
                        fg = isFuture
                            ? context.monoInkMuted
                            : context.monoInkSecondary;
                      }

                      return InkWell(
                        onTap: isFuture
                            ? null
                            : () => setState(() => _pickedDay = date),
                        borderRadius: BorderRadius.circular(11),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 160),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: bg,
                            borderRadius: BorderRadius.circular(11),
                            border: Border.all(
                              color: isToday && !isSelected
                                  ? context.monoInk
                                  : Colors.transparent,
                              width: 1.4,
                            ),
                          ),
                          child: Text(
                            '$dayNum',
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: isSelected || isToday
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: fg,
                              fontFeatures: const [FontFeature.tabularFigures()],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Less', style: Theme.of(context).textTheme.labelSmall),
                      const SizedBox(width: 6),
                      for (final alpha in [0.0, 0.22, 0.5, 0.85])
                        Container(
                          width: 12,
                          height: 12,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            color: alpha == 0
                                ? context.monoSurfaceElevated
                                : context.monoInk.withValues(alpha: alpha),
                            borderRadius: BorderRadius.circular(3),
                            border: Border.all(color: context.monoBorder),
                          ),
                        ),
                      const SizedBox(width: 2),
                      Text('More', style: Theme.of(context).textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),
            Row(
              children: [
                Text(
                  DateFormat('EEEE, MMM d').format(_pickedDay).toUpperCase(),
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const Spacer(),
                Text(
                  '$pickedDone / $pickedTotal completed',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            if (pickedHabits.isEmpty)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: context.monoSurface,
                  borderRadius: BorderRadius.circular(MonoRadius.lg),
                  border: Border.all(color: context.monoBorder),
                ),
                child: Text(
                  'No habits scheduled on this day.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              )
            else
              ...pickedHabits.map((h) {
                final done = h.isCompletedOn(_pickedDay);
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(MonoRadius.md),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => HabitDetailScreen(habitId: h.id),
                        ),
                      );
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: context.monoSurfaceElevated,
                        borderRadius: BorderRadius.circular(MonoRadius.md),
                        border: Border.all(color: context.monoBorder),
                      ),
                      child: Row(
                        children: [
                          Icon(h.icon, size: 19, color: context.monoInk),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              h.name,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          IconButton(
                            onPressed: () =>
                                controller.toggleHabitOnDate(h.id, _pickedDay),
                            icon: Icon(
                              done
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              color: done
                                  ? context.monoInk
                                  : context.monoInkMuted,
                            ),
                            tooltip: done ? 'Mark incomplete' : 'Mark complete',
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }
}

class _CompactSummary extends StatelessWidget {
  const _CompactSummary({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: context.monoSurfaceElevated,
        borderRadius: BorderRadius.circular(MonoRadius.lg),
        border: Border.all(color: context.monoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.labelSmall),
          const SizedBox(height: 4),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
          ),
        ],
      ),
    );
  }
}
