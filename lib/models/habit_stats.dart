import 'package:material_ui/material_ui.dart';
import 'habit.dart';

class Milestone {
  const Milestone({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.current,
    required this.target,
  });

  final String id;
  final String title;
  final String subtitle;
  final IconData icon;
  final int current;
  final int target;

  bool get unlocked => current >= target;
  double get progress => target <= 0 ? 0 : (current / target).clamp(0.0, 1.0);
}

class HabitStats {
  const HabitStats._();

  /// Computes the current active streak ending today (or yesterday if today isn't done yet).
  static int currentStreak(Habit habit, {DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    final start = dateOnly(habit.createdAt);

    if (habit.frequency == HabitFrequency.weeklyTarget) {
      int streakWeeks = 0;
      DateTime weekStart = _startOfWeek(today);
      while (!weekStart.isBefore(_startOfWeek(start))) {
        final count = _completionsInWeek(habit, weekStart);
        if (count >= habit.weeklyTarget) {
          streakWeeks++;
        } else if (weekStart != _startOfWeek(today)) {
          break;
        }
        weekStart = weekStart.subtract(const Duration(days: 7));
        if (streakWeeks > 200) break;
      }
      return streakWeeks;
    }

    int streak = 0;
    DateTime cursor = today;

    // Allow streak to stay alive if today is scheduled but not yet completed.
    if (habit.isScheduledFor(cursor) && !habit.isCompletedOn(cursor)) {
      cursor = cursor.subtract(const Duration(days: 1));
    }

    int guard = 0;
    while (guard < 730) {
      guard++;
      if (habit.isScheduledFor(cursor)) {
        if (habit.isCompletedOn(cursor)) {
          streak++;
        } else {
          break;
        }
      }
      if (cursor.isBefore(start) && habit.logs.isEmpty) break;
      cursor = cursor.subtract(const Duration(days: 1));
      if (cursor.isBefore(start.subtract(const Duration(days: 365)))) break;
    }
    return streak;
  }

  /// Computes the longest streak ever achieved for this habit.
  static int bestStreak(Habit habit, {DateTime? now}) {
    if (habit.logs.isEmpty) return 0;
    final today = dateOnly(now ?? DateTime.now());

    if (habit.frequency == HabitFrequency.weeklyTarget) {
      final sortedDates = habit.logs.keys.map(parseDateKey).toList()..sort();
      if (sortedDates.isEmpty) return 0;
      DateTime weekStart = _startOfWeek(sortedDates.first);
      final endWeek = _startOfWeek(today);
      int best = 0;
      int run = 0;
      while (!weekStart.isAfter(endWeek)) {
        if (_completionsInWeek(habit, weekStart) >= habit.weeklyTarget) {
          run++;
          if (run > best) best = run;
        } else {
          run = 0;
        }
        weekStart = weekStart.add(const Duration(days: 7));
      }
      return best;
    }

    final sortedDates = habit.logs.keys.map(parseDateKey).toList()..sort();
    DateTime cursor = sortedDates.first;
    int best = 0;
    int run = 0;

    while (!cursor.isAfter(today)) {
      if (habit.isScheduledFor(cursor)) {
        if (habit.isCompletedOn(cursor)) {
          run++;
          if (run > best) best = run;
        } else {
          run = 0;
        }
      }
      cursor = cursor.add(const Duration(days: 1));
    }
    return best;
  }

  /// Total number of completed days for a habit.
  static int totalCompletions(Habit habit) {
    int count = 0;
    for (final v in habit.logs.values) {
      if (v >= habit.goalTarget) count++;
    }
    return count;
  }

  /// Completion rate (0.0 - 1.0) over the last [days] days including today.
  static double completionRate(Habit habit, {int days = 30, DateTime? now}) {
    final today = dateOnly(now ?? DateTime.now());
    int scheduled = 0;
    int completed = 0;

    for (int i = 0; i < days; i++) {
      final d = today.subtract(Duration(days: i));
      if (habit.isScheduledFor(d)) {
        scheduled++;
        if (habit.isCompletedOn(d)) completed++;
      }
    }
    if (scheduled == 0) return 0;
    return (completed / scheduled).clamp(0.0, 1.0);
  }

  /// Completions within the calendar week containing [reference].
  static int completionsThisWeek(
    Habit habit, {
    DateTime? reference,
    bool weekStartsOnMonday = true,
  }) {
    final ref = dateOnly(reference ?? DateTime.now());
    final start = _startOfWeek(ref, monday: weekStartsOnMonday);
    return _completionsInWeek(habit, start);
  }

  /// Completions within the given month.
  static int completionsInMonth(Habit habit, int year, int month) {
    final prefix = '$year-${month.toString().padLeft(2, '0')}-';
    int count = 0;
    for (final entry in habit.logs.entries) {
      if (entry.key.startsWith(prefix) && entry.value >= habit.goalTarget) {
        count++;
      }
    }
    return count;
  }

  /// Overall daily completion ratio (0.0 - 1.0) across active habits on [day].
  static double overallCompletionForDay(List<Habit> habits, DateTime day) {
    final scheduled =
        habits.where((h) => !h.archived && h.isScheduledFor(day)).toList();
    if (scheduled.isEmpty) return 0;
    double sum = 0;
    for (final h in scheduled) {
      sum += h.completionFractionOn(day);
    }
    return (sum / scheduled.length).clamp(0.0, 1.0);
  }

  /// Returns count of completed / scheduled habits for [day].
  static (int completed, int total) countsForDay(
    List<Habit> habits,
    DateTime day,
  ) {
    final scheduled =
        habits.where((h) => !h.archived && h.isScheduledFor(day)).toList();
    final completed = scheduled.where((h) => h.isCompletedOn(day)).length;
    return (completed, scheduled.length);
  }

  /// Counts total consecutive perfect days across all active habits.
  static int perfectDaysCount(List<Habit> habits, {int lookback = 60, DateTime? now}) {
    final active = habits.where((h) => !h.archived).toList();
    if (active.isEmpty) return 0;
    final today = dateOnly(now ?? DateTime.now());
    int perfect = 0;
    for (int i = 0; i < lookback; i++) {
      final d = today.subtract(Duration(days: i));
      final (done, total) = countsForDay(active, d);
      if (total > 0 && done == total) perfect++;
    }
    return perfect;
  }

  /// Builds achievement milestones from current habit data.
  static List<Milestone> buildMilestones(List<Habit> habits, {DateTime? now}) {
    final active = habits.where((h) => !h.archived).toList();
    int totalLogs = 0;
    int maxBestStreak = 0;
    for (final h in habits) {
      totalLogs += totalCompletions(h);
      final b = bestStreak(h, now: now);
      if (b > maxBestStreak) maxBestStreak = b;
    }
    final perfectDays = perfectDaysCount(habits, lookback: 90, now: now);

    return [
      Milestone(
        id: 'first_step',
        title: 'First Step',
        subtitle: 'Complete your first habit',
        icon: Icons.flag_outlined,
        current: totalLogs.clamp(0, 1),
        target: 1,
      ),
      Milestone(
        id: 'streak_3',
        title: 'Spark',
        subtitle: 'Reach a 3-day streak',
        icon: Icons.bolt_outlined,
        current: maxBestStreak.clamp(0, 3),
        target: 3,
      ),
      Milestone(
        id: 'streak_7',
        title: 'Rhythm',
        subtitle: 'Hold a 7-day streak',
        icon: Icons.graphic_eq_rounded,
        current: maxBestStreak.clamp(0, 7),
        target: 7,
      ),
      Milestone(
        id: 'streak_14',
        title: 'Momentum',
        subtitle: 'Hold a 14-day streak',
        icon: Icons.trending_up_rounded,
        current: maxBestStreak.clamp(0, 14),
        target: 14,
      ),
      Milestone(
        id: 'streak_30',
        title: 'Mastery',
        subtitle: 'Hold a 30-day streak',
        icon: Icons.workspace_premium_outlined,
        current: maxBestStreak.clamp(0, 30),
        target: 30,
      ),
      Milestone(
        id: 'century',
        title: 'Century',
        subtitle: 'Log 100 total completions',
        icon: Icons.all_inclusive_rounded,
        current: totalLogs.clamp(0, 100),
        target: 100,
      ),
      Milestone(
        id: 'perfect_day',
        title: 'Clean Slate',
        subtitle: 'Complete every habit in a day',
        icon: Icons.done_all_rounded,
        current: perfectDays.clamp(0, 1),
        target: 1,
      ),
      Milestone(
        id: 'perfect_7',
        title: 'Unbroken Week',
        subtitle: 'Achieve 7 perfect days',
        icon: Icons.calendar_today_outlined,
        current: perfectDays.clamp(0, 7),
        target: 7,
      ),
      Milestone(
        id: 'five_habits',
        title: 'Architect',
        subtitle: 'Maintain 5 active habits',
        icon: Icons.grid_view_rounded,
        current: active.length.clamp(0, 5),
        target: 5,
      ),
    ];
  }

  static DateTime _startOfWeek(DateTime day, {bool monday = true}) {
    final diff = monday ? day.weekday - 1 : day.weekday % 7;
    return dateOnly(day.subtract(Duration(days: diff)));
  }

  static int _completionsInWeek(Habit habit, DateTime weekStart) {
    int count = 0;
    for (int i = 0; i < 7; i++) {
      final d = weekStart.add(Duration(days: i));
      if (habit.isCompletedOn(d)) count++;
    }
    return count;
  }
}
