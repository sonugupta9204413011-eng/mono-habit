import 'package:material_ui/material_ui.dart';

class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.light,
    this.notificationsEnabled = true,
    this.morningSummaryEnabled = true,
    this.morningSummaryHour = 8,
    this.morningSummaryMinute = 0,
    this.eveningCheckInEnabled = true,
    this.eveningCheckInHour = 21,
    this.eveningCheckInMinute = 0,
    this.hapticsEnabled = true,
    this.weekStartsOnMonday = true,
    this.showCompletedAtBottom = true,
  });

  final ThemeMode themeMode;
  final bool notificationsEnabled;
  final bool morningSummaryEnabled;
  final int morningSummaryHour;
  final int morningSummaryMinute;
  final bool eveningCheckInEnabled;
  final int eveningCheckInHour;
  final int eveningCheckInMinute;
  final bool hapticsEnabled;
  final bool weekStartsOnMonday;
  final bool showCompletedAtBottom;

  String formatTime(int hour, int minute) {
    final h = hour % 12 == 0 ? 12 : hour % 12;
    final m = minute.toString().padLeft(2, '0');
    final period = hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? notificationsEnabled,
    bool? morningSummaryEnabled,
    int? morningSummaryHour,
    int? morningSummaryMinute,
    bool? eveningCheckInEnabled,
    int? eveningCheckInHour,
    int? eveningCheckInMinute,
    bool? hapticsEnabled,
    bool? weekStartsOnMonday,
    bool? showCompletedAtBottom,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      morningSummaryEnabled:
          morningSummaryEnabled ?? this.morningSummaryEnabled,
      morningSummaryHour: morningSummaryHour ?? this.morningSummaryHour,
      morningSummaryMinute: morningSummaryMinute ?? this.morningSummaryMinute,
      eveningCheckInEnabled:
          eveningCheckInEnabled ?? this.eveningCheckInEnabled,
      eveningCheckInHour: eveningCheckInHour ?? this.eveningCheckInHour,
      eveningCheckInMinute: eveningCheckInMinute ?? this.eveningCheckInMinute,
      hapticsEnabled: hapticsEnabled ?? this.hapticsEnabled,
      weekStartsOnMonday: weekStartsOnMonday ?? this.weekStartsOnMonday,
      showCompletedAtBottom:
          showCompletedAtBottom ?? this.showCompletedAtBottom,
    );
  }

  Map<String, dynamic> toJson() => {
        'themeMode': themeMode.name,
        'notificationsEnabled': notificationsEnabled,
        'morningSummaryEnabled': morningSummaryEnabled,
        'morningSummaryHour': morningSummaryHour,
        'morningSummaryMinute': morningSummaryMinute,
        'eveningCheckInEnabled': eveningCheckInEnabled,
        'eveningCheckInHour': eveningCheckInHour,
        'eveningCheckInMinute': eveningCheckInMinute,
        'hapticsEnabled': hapticsEnabled,
        'weekStartsOnMonday': weekStartsOnMonday,
        'showCompletedAtBottom': showCompletedAtBottom,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      themeMode: ThemeMode.values.firstWhere(
        (m) => m.name == json['themeMode'],
        orElse: () => ThemeMode.light,
      ),
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      morningSummaryEnabled: json['morningSummaryEnabled'] as bool? ?? true,
      morningSummaryHour: (json['morningSummaryHour'] as num?)?.toInt() ?? 8,
      morningSummaryMinute:
          (json['morningSummaryMinute'] as num?)?.toInt() ?? 0,
      eveningCheckInEnabled: json['eveningCheckInEnabled'] as bool? ?? true,
      eveningCheckInHour: (json['eveningCheckInHour'] as num?)?.toInt() ?? 21,
      eveningCheckInMinute:
          (json['eveningCheckInMinute'] as num?)?.toInt() ?? 0,
      hapticsEnabled: json['hapticsEnabled'] as bool? ?? true,
      weekStartsOnMonday: json['weekStartsOnMonday'] as bool? ?? true,
      showCompletedAtBottom: json['showCompletedAtBottom'] as bool? ?? true,
    );
  }
}
