import 'package:flutter/foundation.dart';
import '../models/app_settings.dart';
import '../models/habit.dart';

/// Represents a scheduled reminder entry managed by [NotificationService].
class ScheduledReminder {
  const ScheduledReminder({
    required this.id,
    required this.title,
    required this.body,
    required this.hour,
    required this.minute,
  });

  final String id;
  final String title;
  final String body;
  final int hour;
  final int minute;
}

/// Manages local reminder schedules for habits and daily summaries.
///
/// Tracks the active schedule cleanly in memory so Android notification
/// channels can be synchronized whenever habits or settings change.
class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final List<ScheduledReminder> _activeReminders = [];

  List<ScheduledReminder> get activeReminders =>
      List.unmodifiable(_activeReminders);

  void syncSchedule({
    required List<Habit> habits,
    required AppSettings settings,
  }) {
    _activeReminders.clear();
    if (!settings.notificationsEnabled) {
      debugPrint('[MonoNotifications] Global notifications paused.');
      return;
    }

    if (settings.morningSummaryEnabled) {
      _activeReminders.add(
        ScheduledReminder(
          id: 'morning_summary',
          title: 'Morning focus',
          body: 'Review today’s habits and set your pace.',
          hour: settings.morningSummaryHour,
          minute: settings.morningSummaryMinute,
        ),
      );
    }

    if (settings.eveningCheckInEnabled) {
      _activeReminders.add(
        ScheduledReminder(
          id: 'evening_checkin',
          title: 'Evening check-in',
          body: 'Close the loop on any remaining habits.',
          hour: settings.eveningCheckInHour,
          minute: settings.eveningCheckInMinute,
        ),
      );
    }

    for (final h in habits) {
      if (!h.archived && h.reminderEnabled) {
        _activeReminders.add(
          ScheduledReminder(
            id: 'habit_${h.id}',
            title: h.name,
            body: h.isCountBased
                ? 'Goal: ${h.goalLabel} today'
                : 'Time for your scheduled habit',
            hour: h.reminderHour,
            minute: h.reminderMinute,
          ),
        );
      }
    }

    debugPrint(
      '[MonoNotifications] Synchronized ${_activeReminders.length} reminder(s).',
    );
  }
}
