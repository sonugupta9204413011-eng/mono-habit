import 'dart:math';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../models/app_settings.dart';
import '../models/habit.dart';
import '../models/habit_stats.dart';
import '../services/notification_service.dart';
import '../services/storage_service.dart';

class HabitController extends ChangeNotifier {
  HabitController({StorageService? storage})
      : _storage = storage ?? StorageService();

  final StorageService _storage;

  List<Habit> _habits = [];
  AppSettings _settings = const AppSettings();
  DateTime _selectedDate = dateOnly(DateTime.now());
  HabitCategory? _categoryFilter;
  bool _loaded = false;
  int _idCounter = 1;

  bool get isLoaded => _loaded;
  List<Habit> get allHabits => List.unmodifiable(_habits);
  AppSettings get settings => _settings;
  DateTime get selectedDate => _selectedDate;
  HabitCategory? get categoryFilter => _categoryFilter;

  List<Habit> get activeHabits {
    final list = _habits.where((h) => !h.archived).toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));
    return list;
  }

  List<Habit> get archivedHabits =>
      _habits.where((h) => h.archived).toList()
        ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

  List<Habit> habitsForDate(DateTime day, {bool respectFilter = false}) {
    final list = activeHabits.where((h) {
      if (!h.isScheduledFor(day)) return false;
      if (respectFilter && _categoryFilter != null) {
        return h.category == _categoryFilter;
      }
      return true;
    }).toList();

    if (_settings.showCompletedAtBottom) {
      list.sort((a, b) {
        final ac = a.isCompletedOn(day) ? 1 : 0;
        final bc = b.isCompletedOn(day) ? 1 : 0;
        if (ac != bc) return ac.compareTo(bc);
        return a.sortOrder.compareTo(b.sortOrder);
      });
    }
    return list;
  }

  double get selectedDayProgress =>
      HabitStats.overallCompletionForDay(_habits, _selectedDate);

  (int completed, int total) get selectedDayCounts =>
      HabitStats.countsForDay(_habits, _selectedDate);

  Future<void> load() async {
    final initialized = await _storage.hasInitialized();
    _settings = await _storage.loadSettings();

    if (!initialized) {
      _habits = _buildSeedHabits();
      await _storage.saveHabits(_habits);
      await _storage.saveSettings(_settings);
      await _storage.markInitialized();
    } else {
      _habits = await _storage.loadHabits();
    }

    _idCounter = _habits.length + 100;
    NotificationService.instance.syncSchedule(
      habits: _habits,
      settings: _settings,
    );
    _loaded = true;
    notifyListeners();
  }

  void selectDate(DateTime day) {
    final normalized = dateOnly(day);
    if (normalized == _selectedDate) return;
    _selectedDate = normalized;
    notifyListeners();
  }

  void setCategoryFilter(HabitCategory? category) {
    if (_categoryFilter == category) {
      _categoryFilter = null;
    } else {
      _categoryFilter = category;
    }
    notifyListeners();
  }

  Habit? byId(String id) {
    for (final h in _habits) {
      if (h.id == id) return h;
    }
    return null;
  }

  Future<void> addHabit({
    required String name,
    String description = '',
    String iconKey = 'check',
    HabitCategory category = HabitCategory.routine,
    HabitFrequency frequency = HabitFrequency.daily,
    List<int> targetDays = const [1, 2, 3, 4, 5, 6, 7],
    int weeklyTarget = 3,
    int goalTarget = 1,
    String goalUnit = '',
    bool reminderEnabled = false,
    int reminderHour = 8,
    int reminderMinute = 0,
  }) async {
    final nextOrder = _habits.isEmpty
        ? 0
        : _habits.map((h) => h.sortOrder).reduce(max) + 1;
    final habit = Habit(
      id: 'h_${DateTime.now().microsecondsSinceEpoch}_${_idCounter++}',
      name: name.trim(),
      description: description.trim(),
      iconKey: iconKey,
      category: category,
      frequency: frequency,
      targetDays: targetDays,
      weeklyTarget: weeklyTarget,
      goalTarget: goalTarget < 1 ? 1 : goalTarget,
      goalUnit: goalUnit.trim(),
      reminderEnabled: reminderEnabled,
      reminderHour: reminderHour,
      reminderMinute: reminderMinute,
      createdAt: dateOnly(DateTime.now()),
      sortOrder: nextOrder,
    );
    _habits = [..._habits, habit];
    await _persist();
    notifyListeners();
  }

  Future<void> updateHabit(Habit updated) async {
    _habits = _habits.map((h) => h.id == updated.id ? updated : h).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> deleteHabit(String id) async {
    _habits = _habits.where((h) => h.id != id).toList();
    await _persist();
    notifyListeners();
  }

  Future<void> toggleArchive(String id) async {
    _habits = _habits
        .map((h) => h.id == id ? h.copyWith(archived: !h.archived) : h)
        .toList();
    await _persist();
    notifyListeners();
  }

  Future<void> reorderHabits(int oldIndex, int newIndex, List<Habit> visible) async {
    final moved = List<Habit>.from(visible);
    final item = moved.removeAt(oldIndex);
    moved.insert(newIndex, item);

    final orderMap = <String, int>{};
    for (int i = 0; i < moved.length; i++) {
      orderMap[moved[i].id] = i;
    }

    int trailing = moved.length;
    _habits = _habits.map((h) {
      if (orderMap.containsKey(h.id)) {
        return h.copyWith(sortOrder: orderMap[h.id]);
      }
      return h.copyWith(sortOrder: trailing++);
    }).toList();

    await _persist();
    notifyListeners();
  }

  /// Toggles full completion for a habit on [day]. Returns previous count.
  Future<int> toggleHabitOnDate(String id, DateTime day) async {
    final habit = byId(id);
    if (habit == null) return 0;
    final key = dateKey(day);
    final prev = habit.logs[key] ?? 0;
    final next = prev >= habit.goalTarget ? 0 : habit.goalTarget;
    await _setCount(habit, key, next);
    if (_settings.hapticsEnabled) {
      if (next >= habit.goalTarget) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.selectionClick();
      }
    }
    return prev;
  }

  Future<void> incrementHabitOnDate(String id, DateTime day) async {
    final habit = byId(id);
    if (habit == null) return;
    final key = dateKey(day);
    final prev = habit.logs[key] ?? 0;
    final next = prev + 1;
    await _setCount(habit, key, next);
    if (_settings.hapticsEnabled) {
      if (next == habit.goalTarget) {
        HapticFeedback.mediumImpact();
      } else {
        HapticFeedback.lightImpact();
      }
    }
  }

  Future<void> decrementHabitOnDate(String id, DateTime day) async {
    final habit = byId(id);
    if (habit == null) return;
    final key = dateKey(day);
    final prev = habit.logs[key] ?? 0;
    if (prev <= 0) return;
    await _setCount(habit, key, prev - 1);
    if (_settings.hapticsEnabled) {
      HapticFeedback.selectionClick();
    }
  }

  Future<void> setHabitProgressOnDate(String id, DateTime day, int value) async {
    final habit = byId(id);
    if (habit == null) return;
    await _setCount(habit, dateKey(day), value < 0 ? 0 : value);
  }

  Future<void> _setCount(Habit habit, String key, int value) async {
    final newLogs = Map<String, int>.from(habit.logs);
    if (value <= 0) {
      newLogs.remove(key);
    } else {
      newLogs[key] = value;
    }
    _habits = _habits
        .map((h) => h.id == habit.id ? h.copyWith(logs: newLogs) : h)
        .toList();
    await _persist();
    notifyListeners();
  }

  Future<void> updateSettings(AppSettings updated) async {
    _settings = updated;
    await _storage.saveSettings(_settings);
    NotificationService.instance.syncSchedule(
      habits: _habits,
      settings: _settings,
    );
    notifyListeners();
  }

  Future<String> exportDataJson() => _storage.exportJson(_habits, _settings);

  Future<void> clearAllData() async {
    _habits = [];
    await _storage.saveHabits(_habits);
    NotificationService.instance.syncSchedule(
      habits: _habits,
      settings: _settings,
    );
    notifyListeners();
  }

  Future<void> restoreSampleData() async {
    _habits = _buildSeedHabits();
    await _storage.saveHabits(_habits);
    NotificationService.instance.syncSchedule(
      habits: _habits,
      settings: _settings,
    );
    notifyListeners();
  }

  Future<void> _persist() async {
    await _storage.saveHabits(_habits);
    NotificationService.instance.syncSchedule(
      habits: _habits,
      settings: _settings,
    );
  }

  List<Habit> _buildSeedHabits() {
    final today = dateOnly(DateTime.now());
    final rng = Random(42);

    Map<String, int> generateLogs(
      double probability,
      int goal, {
      List<int>? allowedDays,
      bool completeToday = false,
      int partialToday = 0,
      int recentStreak = 0,
    }) {
      final logs = <String, int>{};
      for (int i = 1; i <= 40; i++) {
        final d = today.subtract(Duration(days: i));
        if (allowedDays != null && !allowedDays.contains(d.weekday)) continue;
        if (i <= recentStreak || rng.nextDouble() < probability) {
          logs[dateKey(d)] = goal;
        }
      }
      if (completeToday) {
        logs[dateKey(today)] = goal;
      } else if (partialToday > 0) {
        logs[dateKey(today)] = partialToday;
      }
      return logs;
    }

    final created = today.subtract(const Duration(days: 40));

    return [
      Habit(
        id: 'seed_1',
        name: 'Morning Meditation',
        description: 'Quiet breathwork before checking the phone.',
        iconKey: 'meditate',
        category: HabitCategory.mind,
        frequency: HabitFrequency.daily,
        goalTarget: 1,
        reminderEnabled: true,
        reminderHour: 7,
        reminderMinute: 15,
        createdAt: created,
        sortOrder: 0,
        logs: generateLogs(0.84, 1, completeToday: true, recentStreak: 11),
      ),
      Habit(
        id: 'seed_2',
        name: 'Hydration',
        description: 'Keep a glass carafe on the desk.',
        iconKey: 'water',
        category: HabitCategory.body,
        frequency: HabitFrequency.daily,
        goalTarget: 8,
        goalUnit: 'glasses',
        reminderEnabled: true,
        reminderHour: 10,
        reminderMinute: 0,
        createdAt: created,
        sortOrder: 1,
        logs: generateLogs(0.76, 8, partialToday: 5, recentStreak: 6),
      ),
      Habit(
        id: 'seed_3',
        name: 'Deep Work Block',
        description: 'Ninety minutes of uninterrupted focus.',
        iconKey: 'code',
        category: HabitCategory.work,
        frequency: HabitFrequency.weekdays,
        targetDays: const [1, 2, 3, 4, 5],
        goalTarget: 1,
        reminderEnabled: true,
        reminderHour: 9,
        reminderMinute: 30,
        createdAt: created,
        sortOrder: 2,
        logs: generateLogs(
          0.82,
          1,
          allowedDays: const [1, 2, 3, 4, 5],
          completeToday: true,
          recentStreak: 5,
        ),
      ),
      Habit(
        id: 'seed_4',
        name: 'Read Non-Fiction',
        description: 'Slow, attentive reading with brief margin notes.',
        iconKey: 'book',
        category: HabitCategory.craft,
        frequency: HabitFrequency.daily,
        goalTarget: 20,
        goalUnit: 'pages',
        reminderEnabled: true,
        reminderHour: 21,
        reminderMinute: 0,
        createdAt: created,
        sortOrder: 3,
        logs: generateLogs(0.72, 20, partialToday: 12, recentStreak: 4),
      ),
      Habit(
        id: 'seed_5',
        name: 'Evening Walk',
        description: 'Step outside without headphones to unwind.',
        iconKey: 'walk',
        category: HabitCategory.body,
        frequency: HabitFrequency.weeklyTarget,
        weeklyTarget: 5,
        goalTarget: 1,
        reminderEnabled: false,
        reminderHour: 18,
        reminderMinute: 30,
        createdAt: created,
        sortOrder: 4,
        logs: generateLogs(0.68, 1, recentStreak: 2),
      ),
      Habit(
        id: 'seed_6',
        name: 'Write in Journal',
        description: 'Three concise reflections to close the day.',
        iconKey: 'journal',
        category: HabitCategory.mind,
        frequency: HabitFrequency.daily,
        goalTarget: 1,
        reminderEnabled: true,
        reminderHour: 22,
        reminderMinute: 0,
        createdAt: created,
        sortOrder: 5,
        logs: generateLogs(0.7, 1, recentStreak: 3),
      ),
    ];
  }
}

/// Exposes [HabitController] cleanly across the widget tree without extra packages.
class HabitScope extends InheritedNotifier<HabitController> {
  const HabitScope({
    super.key,
    required HabitController controller,
    required super.child,
  }) : super(notifier: controller);

  static HabitController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HabitScope>();
    assert(scope != null, 'No HabitScope found in context.');
    return scope!.notifier!;
  }
}
