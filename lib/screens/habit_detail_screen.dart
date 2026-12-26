import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/habit.dart';
import '../models/habit_stats.dart';
import '../state/habit_controller.dart';
import '../theme/mono_theme.dart';
import '../widgets/habit_form_sheet.dart';

class HabitDetailScreen extends StatefulWidget {
  const HabitDetailScreen({super.key, required this.habitId});
  final String habitId;

  @override
  State<HabitDetailScreen> createState() => _HabitDetailScreenState();
}

class _HabitDetailScreenState extends State<HabitDetailScreen> {
  late DateTime _month;

  @override
  void initState() {
    super.initState();
    final now = dateOnly(DateTime.now());
    _month = DateTime(now.year, now.month, 1);
  }

  Future<void> _confirmDelete(BuildContext context, Habit habit) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          'This will permanently remove "${habit.name}" and its history.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      await HabitScope.of(context).deleteHabit(habit.id);
      if (context.mounted) Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final controller = HabitScope.of(context);
    final habit = controller.byId(widget.habitId);

    if (habit == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Habit not found.')),
      );
    }

    final today = dateOnly(DateTime.now());
    final currentStreak = HabitStats.currentStreak(habit);
    final bestStreak = HabitStats.bestStreak(habit);
    final total = HabitStats.totalCompletions(habit);
    final rate30 = HabitStats.completionRate(habit, days: 30);
    final doneToday = habit.isCompletedOn(today);
    final progressToday = habit.progressOn(today);

    final startMonday = controller.settings.weekStartsOnMonday;
    final daysInMonth = DateUtils.getDaysInMonth(_month.year, _month.month);
    final leadingBlanks =
        startMonday ? (_month.weekday - 1) : (_month.weekday % 7);
    final dayLabels = startMonday
        ? const ['M', 'T', 'W', 'T', 'F', 'S', 'S']
        : const ['S', 'M', 'T', 'W', 'T', 'F', 'S'];

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed: () => showHabitFormSheet(context, existing: habit),
            icon: const Icon(Icons.edit_outlined),
            tooltip: 'Edit habit',
          ),
          PopupMenuButton<String>(
            onSelected: (value) async {
              if (value == 'archive') {
                await controller.toggleArchive(habit.id);
              } else if (value == 'delete') {
                await _confirmDelete(context, habit);
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: 'archive',
                child: Text(habit.archived ? 'Unarchive habit' : 'Archive habit'),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Text('Delete habit'),
              ),
            ],
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 40),
        children: [
          // Hero header
          Row(
            children: [
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  color: context.monoInk,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(habit.icon, size: 28, color: context.monoBg),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      habit.name,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${habit.category.label} · ${habit.frequencyLabel}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),

          if (habit.description.isNotEmpty) ...[
            const SizedBox(height: 14),
            Text(
              habit.description,
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: context.monoInkSecondary,
                  ),
            ),
          ],

          const SizedBox(height: 16),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _InfoChip(icon: Icons.flag_outlined, label: habit.goalLabel),
              if (habit.reminderEnabled)
                _InfoChip(
                  icon: Icons.notifications_none_rounded,
                  label: habit.formattedReminder,
                ),
              if (habit.archived)
                const _InfoChip(
                  icon: Icons.archive_outlined,
                  label: 'Archived',
                ),
            ],
          ),

          const SizedBox(height: 20),

          // Today's quick action button
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => controller.toggleHabitOnDate(habit.id, today),
                  icon: Icon(
                    doneToday ? Icons.check_rounded : Icons.circle_outlined,
                    size: 19,
                  ),
                  label: Text(
                    doneToday
                        ? 'Completed today'
                        : habit.isCountBased
                            ? 'Complete all ($progressToday/${habit.goalTarget})'
                            : 'Mark complete for today',
                  ),
                ),
              ),
              if (habit.isCountBased) ...[
                const SizedBox(width: 10),
                IconButton.outlined(
                  onPressed: () =>
                      controller.incrementHabitOnDate(habit.id, today),
                  icon: const Icon(Icons.add_rounded),
                  tooltip: 'Log +1',
                  constraints: const BoxConstraints.tightFor(width: 50, height: 50),
                ),
              ],
            ],
          ),

          const SizedBox(height: 22),

          // Stats grid
          GridView.count(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisCount: 2,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: 1.75,
            children: [
              _MetricTile(
                label: 'CURRENT STREAK',
                value: habit.frequency == HabitFrequency.weeklyTarget
                    ? '${currentStreak}w'
                    : '${currentStreak}d',
              ),
              _MetricTile(
                label: 'BEST STREAK',
                value: habit.frequency == HabitFrequency.weeklyTarget
                    ? '${bestStreak}w'
                    : '${bestStreak}d',
              ),
              _MetricTile(
                label: '30-DAY RATE',
                value: '${(rate30 * 100).round()}%',
              ),
              _MetricTile(
                label: 'TOTAL LOGS',
                value: '$total',
              ),
            ],
          ),

          const SizedBox(height: 22),

          // Monthly interactive calendar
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
                  children: [
                    Text(
                      DateFormat('MMMM yyyy').format(_month),
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const Spacer(),
                    IconButton(
                      onPressed: () => setState(() {
                        _month = DateTime(_month.year, _month.month - 1, 1);
                      }),
                      icon: const Icon(Icons.chevron_left_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                    IconButton(
                      onPressed: () => setState(() {
                        _month = DateTime(_month.year, _month.month + 1, 1);
                      }),
                      icon: const Icon(Icons.chevron_right_rounded),
                      visualDensity: VisualDensity.compact,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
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
                const SizedBox(height: 8),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 7,
                    mainAxisSpacing: 6,
                    crossAxisSpacing: 6,
                  ),
                  itemCount: leadingBlanks + daysInMonth,
                  itemBuilder: (context, index) {
                    if (index < leadingBlanks) return const SizedBox.shrink();
                    final dayNum = index - leadingBlanks + 1;
                    final d = DateTime(_month.year, _month.month, dayNum);
                    final isFuture = d.isAfter(today);
                    final done = habit.isCompletedOn(d);
                    final partial = habit.progressOn(d) > 0 && !done;
                    final isToday = d == today;

                    return InkWell(
                      onTap: isFuture
                          ? null
                          : () => controller.toggleHabitOnDate(habit.id, d),
                      borderRadius: BorderRadius.circular(10),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: done
                              ? context.monoInk
                              : partial
                                  ? context.monoInk.withValues(alpha: 0.25)
                                  : context.monoSurfaceElevated,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isToday && !done
                                ? context.monoInk
                                : Colors.transparent,
                            width: 1.4,
                          ),
                        ),
                        child: Text(
                          '$dayNum',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: done || isToday
                                ? FontWeight.w700
                                : FontWeight.w500,
                            color: done
                                ? context.monoBg
                                : isFuture
                                    ? context.monoInkMuted
                                    : context.monoInk,
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 10),
                Text(
                  'Tap any day to toggle completion',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
      decoration: BoxDecoration(
        color: context.monoSurface,
        borderRadius: BorderRadius.circular(MonoRadius.pill),
        border: Border.all(color: context.monoBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: context.monoInkSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.monoInk,
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: context.monoSurfaceElevated,
        borderRadius: BorderRadius.circular(MonoRadius.lg),
        border: Border.all(color: context.monoBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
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
