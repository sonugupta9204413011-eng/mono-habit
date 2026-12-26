import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import '../services/notification_service.dart';
import '../state/habit_controller.dart';
import '../theme/mono_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _pickTime(
    BuildContext context, {
    required int hour,
    required int minute,
    required ValueChanged<TimeOfDay> onSelected,
  }) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: hour, minute: minute),
    );
    if (picked != null) onSelected(picked);
  }

  Future<void> _showExportDialog(
    BuildContext context,
    HabitController controller,
  ) async {
    final json = await controller.exportDataJson();
    if (!context.mounted) return;
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Export data (JSON)'),
        content: SizedBox(
          width: double.maxFinite,
          height: 260,
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: ctx.monoSurface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: ctx.monoBorder),
            ),
            child: SingleChildScrollView(
              child: SelectableText(
                json,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 11),
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Close'),
          ),
          FilledButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: json));
              if (ctx.mounted) {
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Copied JSON backup to clipboard')),
                );
              }
            },
            icon: const Icon(Icons.copy_rounded, size: 16),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmClearAll(
    BuildContext context,
    HabitController controller,
  ) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear all habits?'),
        content: const Text(
          'This removes every habit and completion record stored on this device.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Clear all'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await controller.clearAllData();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('All habit data cleared')),
        );
      }
    }
  }

  void _showArchivedSheet(
    BuildContext context,
    HabitController controller,
  ) {
    showModalBottomSheet<void>(
      context: context,
      builder: (ctx) {
        final archived = controller.archivedHabits;
        return Padding(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Archived habits',
                style: Theme.of(ctx).textTheme.headlineSmall,
              ),
              const SizedBox(height: 14),
              if (archived.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Text(
                    'No archived habits yet.',
                    style: Theme.of(ctx).textTheme.bodyMedium,
                  ),
                )
              else
                ...archived.map(
                  (h) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(h.icon, color: ctx.monoInk),
                    title: Text(h.name),
                    subtitle: Text(h.frequencyLabel),
                    trailing: TextButton(
                      onPressed: () {
                        controller.toggleArchive(h.id);
                        Navigator.of(ctx).pop();
                      },
                      child: const Text('Restore'),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final controller = HabitScope.of(context);
    final s = controller.settings;
    final reminderCount = NotificationService.instance.activeReminders.length;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 100),
          children: [
            Text('PREFERENCES', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 4),
            Text(
              'Settings',
              style: Theme.of(context).textTheme.headlineMedium,
            ),
            const SizedBox(height: 22),

            // Appearance
            Text('APPEARANCE', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: context.monoSurfaceElevated,
                borderRadius: BorderRadius.circular(MonoRadius.lg),
                border: Border.all(color: context.monoBorder),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Monochrome theme',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Choose pure light, pure dark, or follow system.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    child: SegmentedButton<ThemeMode>(
                      showSelectedIcon: false,
                      segments: const [
                        ButtonSegment(
                          value: ThemeMode.light,
                          icon: Icon(Icons.light_mode_outlined, size: 16),
                          label: Text('Light'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.dark,
                          icon: Icon(Icons.dark_mode_outlined, size: 16),
                          label: Text('Dark'),
                        ),
                        ButtonSegment(
                          value: ThemeMode.system,
                          icon: Icon(Icons.brightness_auto_outlined, size: 16),
                          label: Text('System'),
                        ),
                      ],
                      selected: {s.themeMode},
                      onSelectionChanged: (sel) => controller.updateSettings(
                        s.copyWith(themeMode: sel.first),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Notifications
            Row(
              children: [
                Text(
                  'NOTIFICATIONS',
                  style: Theme.of(context).textTheme.labelMedium,
                ),
                const Spacer(),
                Text(
                  '$reminderCount active',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                SwitchListTile(
                  title: const Text('Reminders'),
                  subtitle: const Text('Enable scheduled habit alerts'),
                  value: s.notificationsEnabled,
                  onChanged: (v) => controller.updateSettings(
                    s.copyWith(notificationsEnabled: v),
                  ),
                ),
                const Divider(),
                ListTile(
                  enabled: s.notificationsEnabled,
                  leading: const Icon(Icons.wb_sunny_outlined, size: 20),
                  title: const Text('Morning focus'),
                  subtitle: Text(
                    s.morningSummaryEnabled
                        ? s.formatTime(s.morningSummaryHour, s.morningSummaryMinute)
                        : 'Off',
                  ),
                  onTap: s.notificationsEnabled
                      ? () => _pickTime(
                            context,
                            hour: s.morningSummaryHour,
                            minute: s.morningSummaryMinute,
                            onSelected: (t) => controller.updateSettings(
                              s.copyWith(
                                morningSummaryEnabled: true,
                                morningSummaryHour: t.hour,
                                morningSummaryMinute: t.minute,
                              ),
                            ),
                          )
                      : null,
                  trailing: Switch(
                    value: s.morningSummaryEnabled && s.notificationsEnabled,
                    onChanged: s.notificationsEnabled
                        ? (v) => controller.updateSettings(
                              s.copyWith(morningSummaryEnabled: v),
                            )
                        : null,
                  ),
                ),
                const Divider(),
                ListTile(
                  enabled: s.notificationsEnabled,
                  leading: const Icon(Icons.bedtime_outlined, size: 20),
                  title: const Text('Evening check-in'),
                  subtitle: Text(
                    s.eveningCheckInEnabled
                        ? s.formatTime(s.eveningCheckInHour, s.eveningCheckInMinute)
                        : 'Off',
                  ),
                  onTap: s.notificationsEnabled
                      ? () => _pickTime(
                            context,
                            hour: s.eveningCheckInHour,
                            minute: s.eveningCheckInMinute,
                            onSelected: (t) => controller.updateSettings(
                              s.copyWith(
                                eveningCheckInEnabled: true,
                                eveningCheckInHour: t.hour,
                                eveningCheckInMinute: t.minute,
                              ),
                            ),
                          )
                      : null,
                  trailing: Switch(
                    value: s.eveningCheckInEnabled && s.notificationsEnabled,
                    onChanged: s.notificationsEnabled
                        ? (v) => controller.updateSettings(
                              s.copyWith(eveningCheckInEnabled: v),
                            )
                        : null,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Behavior
            Text('BEHAVIOR', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                SwitchListTile(
                  title: const Text('Start week on Monday'),
                  subtitle: const Text('Affects calendar and weekly strips'),
                  value: s.weekStartsOnMonday,
                  onChanged: (v) => controller.updateSettings(
                    s.copyWith(weekStartsOnMonday: v),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Sink completed habits'),
                  subtitle: const Text('Move finished items to the bottom'),
                  value: s.showCompletedAtBottom,
                  onChanged: (v) => controller.updateSettings(
                    s.copyWith(showCompletedAtBottom: v),
                  ),
                ),
                const Divider(),
                SwitchListTile(
                  title: const Text('Haptic feedback'),
                  subtitle: const Text('Subtle touch response on check-off'),
                  value: s.hapticsEnabled,
                  onChanged: (v) => controller.updateSettings(
                    s.copyWith(hapticsEnabled: v),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 22),

            // Data management
            Text('DATA', style: Theme.of(context).textTheme.labelMedium),
            const SizedBox(height: 10),
            _SettingsGroup(
              children: [
                ListTile(
                  leading: const Icon(Icons.archive_outlined, size: 20),
                  title: const Text('Archived habits'),
                  subtitle: Text('${controller.archivedHabits.length} archived'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showArchivedSheet(context, controller),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.file_download_outlined, size: 20),
                  title: const Text('Export backup'),
                  subtitle: const Text('Copy local JSON snapshot'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => _showExportDialog(context, controller),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.restore_rounded, size: 20),
                  title: const Text('Restore sample habits'),
                  subtitle: const Text('Reload curated demo dataset'),
                  onTap: () async {
                    await controller.restoreSampleData();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Sample habits restored')),
                      );
                    }
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded, size: 20),
                  title: const Text('Clear all data'),
                  subtitle: const Text('Remove all habits and logs'),
                  onTap: () => _confirmClearAll(context, controller),
                ),
              ],
            ),

            const SizedBox(height: 26),
            Center(
              child: Column(
                children: [
                  Text(
                    'MONO',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                          letterSpacing: 4,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Version 1.0.0 · Local-first monochrome habit tracker',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.monoSurfaceElevated,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(MonoRadius.lg),
        side: BorderSide(color: context.monoBorder),
      ),
      child: Column(children: children),
    );
  }
}
