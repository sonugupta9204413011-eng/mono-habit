import 'package:material_ui/material_ui.dart';

/// How often a habit is scheduled to occur.
enum HabitFrequency {
  daily,
  weekdays, // specific days of week (1=Mon .. 7=Sun)
  weeklyTarget, // X times per week
}

/// High-level categories for organizing habits.
enum HabitCategory {
  mind('Mind', Icons.self_improvement_rounded),
  body('Body', Icons.fitness_center_rounded),
  work('Work', Icons.work_outline_rounded),
  craft('Craft', Icons.edit_outlined),
  routine('Routine', Icons.wb_sunny_outlined),
  social('Social', Icons.people_outline_rounded);

  const HabitCategory(this.label, this.icon);
  final String label;
  final IconData icon;
}

/// Curated monochrome icon catalog stored by stable string key.
class HabitIcons {
  const HabitIcons._();

  static const Map<String, IconData> catalog = {
    'water': Icons.water_drop_outlined,
    'meditate': Icons.self_improvement_rounded,
    'run': Icons.directions_run_rounded,
    'book': Icons.menu_book_outlined,
    'code': Icons.code_rounded,
    'write': Icons.edit_note_rounded,
    'sleep': Icons.bedtime_outlined,
    'walk': Icons.directions_walk_rounded,
    'fitness': Icons.fitness_center_rounded,
    'sun': Icons.wb_sunny_outlined,
    'music': Icons.music_note_outlined,
    'language': Icons.translate_rounded,
    'journal': Icons.book_outlined,
    'no_phone': Icons.phone_disabled_outlined,
    'apple': Icons.restaurant_outlined,
    'coffee': Icons.coffee_outlined,
    'breath': Icons.air_rounded,
    'brain': Icons.psychology_outlined,
    'check': Icons.check_circle_outline_rounded,
    'star': Icons.star_border_rounded,
    'timer': Icons.timer_outlined,
    'clean': Icons.cleaning_services_outlined,
    'finance': Icons.account_balance_wallet_outlined,
    'heart': Icons.favorite_border_rounded,
  };

  static IconData byKey(String key) =>
      catalog[key] ?? Icons.check_circle_outline_rounded;
}

/// Normalizes a DateTime to yyyy-MM-dd string key for reliable local storage.
String dateKey(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Strips time-of-day from a DateTime.
DateTime dateOnly(DateTime date) => DateTime(date.year, date.month, date.day);

/// Parses a yyyy-MM-dd key back into a local DateTime.
DateTime parseDateKey(String key) {
  final parts = key.split('-');
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

class Habit {
  const Habit({
    required this.id,
    required this.name,
    this.description = '',
    this.iconKey = 'check',
    this.category = HabitCategory.routine,
    this.frequency = HabitFrequency.daily,
    this.targetDays = const [1, 2, 3, 4, 5, 6, 7],
    this.weeklyTarget = 3,
    this.goalTarget = 1,
    this.goalUnit = '',
    this.reminderEnabled = false,
    this.reminderHour = 8,
    this.reminderMinute = 0,
    required this.createdAt,
    this.archived = false,
    this.sortOrder = 0,
    this.logs = const {},
  });

  final String id;
  final String name;
  final String description;
  final String iconKey;
  final HabitCategory category;
  final HabitFrequency frequency;

  /// ISO weekday numbers (1 = Monday, 7 = Sunday) used when [frequency] is weekdays.
  final List<int> targetDays;

  /// Times per week target used when [frequency] is weeklyTarget.
  final int weeklyTarget;

  /// Numeric completion goal per scheduled day (1 = standard checkbox habit).
  final int goalTarget;

  /// Optional unit for numeric goal (e.g., "pages", "min", "glasses").
  final String goalUnit;

  final bool reminderEnabled;
  final int reminderHour;
  final int reminderMinute;

  final DateTime createdAt;
  final bool archived;
  final int sortOrder;

  /// Map of yyyy-MM-dd -> completed count for that day.
  final Map<String, int> logs;

  IconData get icon => HabitIcons.byKey(iconKey);

  bool get isCountBased => goalTarget > 1;

  TimeOfDay get reminderTime =>
      TimeOfDay(hour: reminderHour, minute: reminderMinute);

  String get formattedReminder {
    final h = reminderHour % 12 == 0 ? 12 : reminderHour % 12;
    final m = reminderMinute.toString().padLeft(2, '0');
    final period = reminderHour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  String get frequencyLabel {
    switch (frequency) {
      case HabitFrequency.daily:
        return 'Every day';
      case HabitFrequency.weekdays:
        if (targetDays.length == 7) return 'Every day';
        if (targetDays.length == 5 &&
            !targetDays.contains(6) &&
            !targetDays.contains(7)) {
          return 'Weekdays';
        }
        if (targetDays.length == 2 &&
            targetDays.contains(6) &&
            targetDays.contains(7)) {
          return 'Weekends';
        }
        const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
        final sorted = [...targetDays]..sort();
        return sorted.map((d) => names[d - 1]).join(', ');
      case HabitFrequency.weeklyTarget:
        return '$weeklyTarget× per week';
    }
  }

  String get goalLabel {
    if (!isCountBased) return 'Complete once';
    return goalUnit.isEmpty ? '$goalTarget times' : '$goalTarget $goalUnit';
  }

  bool isScheduledFor(DateTime day) {
    switch (frequency) {
      case HabitFrequency.daily:
      case HabitFrequency.weeklyTarget:
        return true;
      case HabitFrequency.weekdays:
        return targetDays.contains(day.weekday);
    }
  }

  int progressOn(DateTime day) => logs[dateKey(day)] ?? 0;

  bool isCompletedOn(DateTime day) => progressOn(day) >= goalTarget;

  double completionFractionOn(DateTime day) {
    if (goalTarget <= 0) return 0;
    return (progressOn(day) / goalTarget).clamp(0.0, 1.0);
  }

  Habit copyWith({
    String? id,
    String? name,
    String? description,
    String? iconKey,
    HabitCategory? category,
    HabitFrequency? frequency,
    List<int>? targetDays,
    int? weeklyTarget,
    int? goalTarget,
    String? goalUnit,
    bool? reminderEnabled,
    int? reminderHour,
    int? reminderMinute,
    DateTime? createdAt,
    bool? archived,
    int? sortOrder,
    Map<String, int>? logs,
  }) {
    return Habit(
      id: id ?? this.id,
      name: name ?? this.name,
      description: description ?? this.description,
      iconKey: iconKey ?? this.iconKey,
      category: category ?? this.category,
      frequency: frequency ?? this.frequency,
      targetDays: targetDays ?? this.targetDays,
      weeklyTarget: weeklyTarget ?? this.weeklyTarget,
      goalTarget: goalTarget ?? this.goalTarget,
      goalUnit: goalUnit ?? this.goalUnit,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      createdAt: createdAt ?? this.createdAt,
      archived: archived ?? this.archived,
      sortOrder: sortOrder ?? this.sortOrder,
      logs: logs ?? this.logs,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'description': description,
        'iconKey': iconKey,
        'category': category.name,
        'frequency': frequency.name,
        'targetDays': targetDays,
        'weeklyTarget': weeklyTarget,
        'goalTarget': goalTarget,
        'goalUnit': goalUnit,
        'reminderEnabled': reminderEnabled,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'createdAt': createdAt.toIso8601String(),
        'archived': archived,
        'sortOrder': sortOrder,
        'logs': logs,
      };

  factory Habit.fromJson(Map<String, dynamic> json) {
    final rawLogs = (json['logs'] as Map<String, dynamic>? ?? {});
    final logs = <String, int>{};
    for (final entry in rawLogs.entries) {
      logs[entry.key] = (entry.value as num).toInt();
    }

    return Habit(
      id: json['id'] as String,
      name: json['name'] as String,
      description: json['description'] as String? ?? '',
      iconKey: json['iconKey'] as String? ?? 'check',
      category: HabitCategory.values.firstWhere(
        (c) => c.name == json['category'],
        orElse: () => HabitCategory.routine,
      ),
      frequency: HabitFrequency.values.firstWhere(
        (f) => f.name == json['frequency'],
        orElse: () => HabitFrequency.daily,
      ),
      targetDays: (json['targetDays'] as List<dynamic>? ?? [1, 2, 3, 4, 5, 6, 7])
          .map((e) => (e as num).toInt())
          .toList(),
      weeklyTarget: (json['weeklyTarget'] as num?)?.toInt() ?? 3,
      goalTarget: (json['goalTarget'] as num?)?.toInt() ?? 1,
      goalUnit: json['goalUnit'] as String? ?? '',
      reminderEnabled: json['reminderEnabled'] as bool? ?? false,
      reminderHour: (json['reminderHour'] as num?)?.toInt() ?? 8,
      reminderMinute: (json['reminderMinute'] as num?)?.toInt() ?? 0,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
      archived: json['archived'] as bool? ?? false,
      sortOrder: (json['sortOrder'] as num?)?.toInt() ?? 0,
      logs: logs,
    );
  }
}
