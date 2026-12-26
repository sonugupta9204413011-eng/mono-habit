import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import '../models/habit.dart';
import '../models/habit_stats.dart';
import '../state/habit_controller.dart';
import '../theme/mono_theme.dart';
import '../widgets/habit_card.dart';
import '../widgets/habit_form_sheet.dart';
import '../widgets/progress_ring.dart';
import 'habit_detail_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _reorderMode = false;

  String _greeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  List<DateTime> _currentWeekDays(DateTime selected, bool startMonday) {
    final diff = startMonday ? selected.weekday - 1 : selected.weekday % 7;
    final start = dateOnly(selected.subtract(Duration(days: diff)));
    return List.generate(7, (i) => start.add(Duration(days: i)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = HabitScope.of(context);
    final selected = controller.selectedDate;
    final today = dateOnly(DateTime.now());
    final isToday = selected == today;
    final progress = controller.selectedDayProgress;
    final (completed, total) = controller.selectedDayCounts;
    final visibleHabits = controller.habitsForDate(selected, respectFilter: true);
    final weekDays =
        _currentWeekDays(selected, controller.settings.weekStartsOnMonday);

    int bestActiveStreak = 0;
    for (final h in controller.activeHabits) {
      final s = HabitStats.currentStreak(h);
      if (s > bestActiveStreak) bestActiveStreak = s;
    }

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 16, 12, 0),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            DateFormat('EEEE, MMM d').format(selected).toUpperCase(),
                            style: Theme.of(context).textTheme.labelMedium,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            isToday ? _greeting() : DateFormat('MMMM d').format(selected),
                            style: Theme.of(context).textTheme.headlineMedium,
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        setState(() => _reorderMode = !_reorderMode);
                      },
                      tooltip: _reorderMode ? 'Done reordering' : 'Reorder habits',
                      icon: Icon(
                        _reorderMode
                            ? Icons.check_rounded
                            : Icons.swap_vert_rounded,
                      ),
                    ),
                    IconButton(
                      onPressed: () {
                        final isDark = context.isDarkMode;
                        controller.updateSettings(
                          controller.settings.copyWith(
                            themeMode: isDark ? ThemeMode.light : ThemeMode.dark,
                          ),
                        );
                      },
                      tooltip: 'Toggle monochrome theme',
                      icon: Icon(
                        context.isDarkMode
                            ? Icons.light_mode_outlined
                            : Icons.dark_mode_outlined,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Progress ring hero card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 18, 20, 0),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: context.monoSurface,
                    borderRadius: BorderRadius.circular(MonoRadius.xl),
                    border: Border.all(color: context.monoBorder),
                  ),
                  child: Row(
                    children: [
                      ProgressRing(
                        progress: progress,
                        size: 108,
                        strokeWidth: 9,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              '${(progress * 100).round()}%',
                              style: Theme.of(context)
                                  .textTheme
                                  .headlineSmall
                                  ?.copyWith(
                                    fontWeight: FontWeight.w700,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                            ),
                            Text(
                              'DONE',
                              style: Theme.of(context).textTheme.labelSmall,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 22),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              completed == total && total > 0
                                  ? 'All complete'
                                  : '$completed of $total habits',
                              style: Theme.of(context).textTheme.titleLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              total == 0
                                  ? 'Add a habit to begin tracking your rhythm.'
                                  : completed == total
                                      ? 'Quietly consistent. Enjoy the rest of your day.'
                                      : '${total - completed} remaining ${isToday ? 'today' : 'on this day'}.',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                _MiniStatPill(
                                  icon: Icons.local_fire_department_outlined,
                                  label: '$bestActiveStreak best streak',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // 7-day strip selector
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: weekDays.map((day) {
                    final isSelected = day == selected;
                    final isDayToday = day == today;
                    final dayRate =
                        HabitStats.overallCompletionForDay(controller.allHabits, day);
                    return Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2.5),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => controller.selectDate(day),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? context.monoInk
                                  : context.monoSurfaceElevated,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: isSelected
                                    ? context.monoInk
                                    : isDayToday
                                        ? context.monoInk.withValues(alpha: 0.45)
                                        : context.monoBorder,
                              ),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  DateFormat('E').format(day).substring(0, 1),
                                  style: Theme.of(context)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: isSelected
                                            ? context.monoBg.withValues(alpha: 0.72)
                                            : context.monoInkMuted,
                                      ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  '${day.day}',
                                  style: Theme.of(context)
                                      .textTheme
                                      .titleSmall
                                      ?.copyWith(
                                        color: isSelected
                                            ? context.monoBg
                                            : context.monoInk,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                ),
                                const SizedBox(height: 5),
                                Container(
                                  width: 5,
                                  height: 5,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: dayRate >= 0.99
                                        ? (isSelected
                                            ? context.monoBg
                                            : context.monoInk)
                                        : dayRate > 0
                                            ? (isSelected
                                                ? context.monoBg.withValues(alpha: 0.5)
                                                : context.monoInkMuted)
                                            : Colors.transparent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),

            // Category filter pills
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.only(top: 18),
                child: SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    children: [
                      _FilterPill(
                        label: 'All',
                        selected: controller.categoryFilter == null,
                        onTap: () => controller.setCategoryFilter(null),
                      ),
                      const SizedBox(width: 8),
                      for (final cat in HabitCategory.values) ...[
                        _FilterPill(
                          label: cat.label,
                          selected: controller.categoryFilter == cat,
                          onTap: () => controller.setCategoryFilter(cat),
                        ),
                        const SizedBox(width: 8),
                      ],
                    ],
                  ),
                ),
              ),
            ),

            // Section header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
                child: Row(
                  children: [
                    Text(
                      _reorderMode
                          ? 'DRAG TO REORDER'
                          : isToday
                              ? "TODAY'S HABITS"
                              : 'SCHEDULED',
                      style: Theme.of(context).textTheme.labelMedium,
                    ),
                    const Spacer(),
                    if (!isToday)
                      TextButton(
                        onPressed: () => controller.selectDate(today),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(horizontal: 10),
                          minimumSize: const Size(0, 30),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: const Text('Back to today'),
                      )
                    else
                      Text(
                        '${visibleHabits.length} active',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                  ],
                ),
              ),
            ),

            if (visibleHabits.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: BoxDecoration(
                          color: context.monoSurface,
                          shape: BoxShape.circle,
                          border: Border.all(color: context.monoBorder),
                        ),
                        child: Icon(
                          Icons.check_rounded,
                          size: 26,
                          color: context.monoInkMuted,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Nothing scheduled here',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        controller.categoryFilter != null
                            ? 'No habits match this category filter.'
                            : 'Tap the + button to build your first habit.',
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                      const SizedBox(height: 18),
                      OutlinedButton.icon(
                        onPressed: () => showHabitFormSheet(context),
                        icon: const Icon(Icons.add_rounded, size: 18),
                        label: const Text('Add habit'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_reorderMode)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                sliver: SliverReorderableList(
                  itemCount: visibleHabits.length,
                  onReorderItem: (oldIndex, newIndex) {
                    controller.reorderHabits(oldIndex, newIndex, visibleHabits);
                  },
                  itemBuilder: (context, index) {
                    final habit = visibleHabits[index];
                    return ReorderableDragStartListener(
                      key: ValueKey(habit.id),
                      index: index,
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: context.monoSurfaceElevated,
                            borderRadius: BorderRadius.circular(MonoRadius.lg),
                            border: Border.all(color: context.monoBorder),
                          ),
                          child: Row(
                            children: [
                              Icon(habit.icon, size: 20, color: context.monoInk),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Text(
                                  habit.name,
                                  style: Theme.of(context).textTheme.titleMedium,
                                ),
                              ),
                              Icon(
                                Icons.drag_handle_rounded,
                                color: context.monoInkMuted,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 104),
                sliver: SliverList.separated(
                  itemCount: visibleHabits.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final habit = visibleHabits[index];
                    return HabitCard(
                      key: ValueKey(habit.id),
                      habit: habit,
                      date: selected,
                      onToggle: () async {
                        final prev =
                            await controller.toggleHabitOnDate(habit.id, selected);
                        if (!context.mounted) return;
                        final nowDone =
                            controller.byId(habit.id)?.isCompletedOn(selected) ??
                                false;
                        ScaffoldMessenger.of(context)
                          ..hideCurrentSnackBar()
                          ..showSnackBar(
                            SnackBar(
                              duration: const Duration(seconds: 2),
                              content: Text(
                                nowDone
                                    ? 'Completed "${habit.name}"'
                                    : 'Unchecked "${habit.name}"',
                              ),
                              action: SnackBarAction(
                                label: 'Undo',
                                textColor: context.monoBg,
                                onPressed: () {
                                  controller.setHabitProgressOnDate(
                                    habit.id,
                                    selected,
                                    prev,
                                  );
                                },
                              ),
                            ),
                          );
                      },
                      onIncrement: () =>
                          controller.incrementHabitOnDate(habit.id, selected),
                      onDecrement: () =>
                          controller.decrementHabitOnDate(habit.id, selected),
                      onOpenDetail: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => HabitDetailScreen(habitId: habit.id),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _MiniStatPill extends StatelessWidget {
  const _MiniStatPill({required this.icon, required this.label});
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: context.monoSurfaceElevated,
        borderRadius: BorderRadius.circular(MonoRadius.pill),
        border: Border.all(color: context.monoBorder),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: context.monoInk),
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(MonoRadius.pill),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? context.monoInk : context.monoSurfaceElevated,
          borderRadius: BorderRadius.circular(MonoRadius.pill),
          border: Border.all(
            color: selected ? context.monoInk : context.monoBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: FontWeight.w600,
            color: selected ? context.monoBg : context.monoInkSecondary,
          ),
        ),
      ),
    );
  }
}
