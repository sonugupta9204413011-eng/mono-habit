import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mono_habit/main.dart';
import 'package:mono_habit/models/habit.dart';
import 'package:mono_habit/models/habit_stats.dart';
import 'package:mono_habit/state/habit_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('HabitStats', () {
    test('calculates current and best streak accurately for daily habits', () {
      final today = dateOnly(DateTime.now());
      final logs = <String, int>{
        dateKey(today): 1,
        dateKey(today.subtract(const Duration(days: 1))): 1,
        dateKey(today.subtract(const Duration(days: 2))): 1,
        dateKey(today.subtract(const Duration(days: 5))): 1,
        dateKey(today.subtract(const Duration(days: 6))): 1,
      };
      final habit = Habit(
        id: 't1',
        name: 'Stretch',
        createdAt: today.subtract(const Duration(days: 10)),
        logs: logs,
      );

      expect(HabitStats.currentStreak(habit, now: today), 3);
      expect(HabitStats.bestStreak(habit, now: today), 3);
      expect(HabitStats.totalCompletions(habit), 5);
    });

    test('computes completion fraction and count-based completion', () {
      final today = dateOnly(DateTime.now());
      final habit = Habit(
        id: 't2',
        name: 'Water',
        goalTarget: 8,
        goalUnit: 'glasses',
        createdAt: today,
        logs: {dateKey(today): 4},
      );

      expect(habit.completionFractionOn(today), 0.5);
      expect(habit.isCompletedOn(today), isFalse);
      expect(habit.copyWith(logs: {dateKey(today): 8}).isCompletedOn(today), isTrue);
    });
  });

  group('HabitController', () {
    test('seeds data on first load and persists toggle updates', () async {
      final controller = HabitController();
      await controller.load();

      expect(controller.isLoaded, isTrue);
      expect(controller.activeHabits.length, greaterThanOrEqualTo(5));

      await controller.addHabit(name: 'Cold Shower', iconKey: 'water');
      final added = controller.activeHabits.firstWhere(
        (h) => h.name == 'Cold Shower',
      );
      final today = dateOnly(DateTime.now());
      expect(added.isCompletedOn(today), isFalse);

      await controller.toggleHabitOnDate(added.id, today);
      expect(controller.byId(added.id)!.isCompletedOn(today), isTrue);

      await controller.deleteHabit(added.id);
      expect(controller.byId(added.id), isNull);
    });
  });

  testWidgets('MonoApp renders dashboard, switches tabs, and toggles theme',
      (tester) async {
    final controller = HabitController();
    await controller.load();

    await tester.pumpWidget(MonoApp(controller: controller));
    await tester.pumpAndSettle();

    // Dashboard visible (incomplete habits shown first above the fold)
    expect(find.text('DONE'), findsOneWidget);
    expect(find.text('Hydration'), findsOneWidget);

    // Switch to Calendar
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();
    expect(find.text('HISTORY'), findsOneWidget);

    // Switch to Analytics
    await tester.tap(find.text('Analytics'));
    await tester.pumpAndSettle();
    expect(find.text('INSIGHTS'), findsOneWidget);
    expect(find.text('COMPLETION RATE'), findsOneWidget);

    // Switch to Settings and toggle Dark theme
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Monochrome theme'), findsOneWidget);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(controller.settings.themeMode, ThemeMode.dark);
  });
}
