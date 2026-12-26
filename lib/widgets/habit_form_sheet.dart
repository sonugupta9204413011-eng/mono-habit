import 'package:material_ui/material_ui.dart';
import '../models/habit.dart';
import '../state/habit_controller.dart';
import '../theme/mono_theme.dart';

/// Opens a modal bottom sheet to create a new habit or edit an existing one.
Future<void> showHabitFormSheet(
  BuildContext context, {
  Habit? existing,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _HabitFormSheet(existing: existing),
  );
}

class _HabitFormSheet extends StatefulWidget {
  const _HabitFormSheet({this.existing});
  final Habit? existing;

  @override
  State<_HabitFormSheet> createState() => _HabitFormSheetState();
}

class _HabitFormSheetState extends State<_HabitFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtrl;
  late final TextEditingController _descCtrl;
  late final TextEditingController _unitCtrl;

  late String _iconKey;
  late HabitCategory _category;
  late HabitFrequency _frequency;
  late Set<int> _targetDays;
  late int _weeklyTarget;
  late int _goalTarget;
  late bool _reminderEnabled;
  late TimeOfDay _reminderTime;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameCtrl = TextEditingController(text: e?.name ?? '');
    _descCtrl = TextEditingController(text: e?.description ?? '');
    _unitCtrl = TextEditingController(text: e?.goalUnit ?? '');
    _iconKey = e?.iconKey ?? 'check';
    _category = e?.category ?? HabitCategory.routine;
    _frequency = e?.frequency ?? HabitFrequency.daily;
    _targetDays = Set<int>.from(e?.targetDays ?? const [1, 2, 3, 4, 5, 6, 7]);
    _weeklyTarget = e?.weeklyTarget ?? 3;
    _goalTarget = e?.goalTarget ?? 1;
    _reminderEnabled = e?.reminderEnabled ?? false;
    _reminderTime = e?.reminderTime ?? const TimeOfDay(hour: 8, minute: 0);
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _descCtrl.dispose();
    _unitCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime,
    );
    if (picked != null && mounted) {
      setState(() => _reminderTime = picked);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final controller = HabitScope.of(context);
    final days = (_targetDays.isEmpty ? {1, 2, 3, 4, 5, 6, 7} : _targetDays)
        .toList()
      ..sort();

    if (widget.existing == null) {
      await controller.addHabit(
        name: _nameCtrl.text,
        description: _descCtrl.text,
        iconKey: _iconKey,
        category: _category,
        frequency: _frequency,
        targetDays: days,
        weeklyTarget: _weeklyTarget,
        goalTarget: _goalTarget,
        goalUnit: _unitCtrl.text,
        reminderEnabled: _reminderEnabled,
        reminderHour: _reminderTime.hour,
        reminderMinute: _reminderTime.minute,
      );
    } else {
      await controller.updateHabit(
        widget.existing!.copyWith(
          name: _nameCtrl.text.trim(),
          description: _descCtrl.text.trim(),
          iconKey: _iconKey,
          category: _category,
          frequency: _frequency,
          targetDays: days,
          weeklyTarget: _weeklyTarget,
          goalTarget: _goalTarget,
          goalUnit: _unitCtrl.text.trim(),
          reminderEnabled: _reminderEnabled,
          reminderHour: _reminderTime.hour,
          reminderMinute: _reminderTime.minute,
        ),
      );
    }

    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        maxChildSize: 0.95,
        minChildSize: 0.55,
        builder: (context, scrollCtrl) {
          return Form(
            key: _formKey,
            child: Column(
              children: [
                const SizedBox(height: 10),
                Container(
                  width: 36,
                  height: 4,
                  decoration: BoxDecoration(
                    color: context.monoBorderStrong,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 16, 12, 8),
                  child: Row(
                    children: [
                      Text(
                        isEditing ? 'Edit habit' : 'New habit',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const Spacer(),
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(Icons.close_rounded),
                        tooltip: 'Close',
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                    children: [
                      _SectionLabel('NAME'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _nameCtrl,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'e.g. Morning run, Read 20 pages',
                        ),
                        validator: (v) {
                          if (v == null || v.trim().isEmpty) {
                            return 'Please enter a habit name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      _SectionLabel('NOTE (OPTIONAL)'),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _descCtrl,
                        maxLines: 2,
                        textCapitalization: TextCapitalization.sentences,
                        decoration: const InputDecoration(
                          hintText: 'Why does this habit matter?',
                        ),
                      ),
                      const SizedBox(height: 22),
                      _SectionLabel('ICON'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: HabitIcons.catalog.entries.map((entry) {
                          final selected = _iconKey == entry.key;
                          return InkWell(
                            onTap: () => setState(() => _iconKey = entry.key),
                            borderRadius: BorderRadius.circular(14),
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 160),
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: selected
                                    ? context.monoInk
                                    : context.monoSurface,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: selected
                                      ? context.monoInk
                                      : context.monoBorder,
                                ),
                              ),
                              child: Icon(
                                entry.value,
                                size: 21,
                                color: selected
                                    ? context.monoBg
                                    : context.monoInk,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
                      _SectionLabel('CATEGORY'),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: HabitCategory.values.map((cat) {
                          final selected = _category == cat;
                          return _MonoChip(
                            label: cat.label,
                            selected: selected,
                            onTap: () => setState(() => _category = cat),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
                      _SectionLabel('FREQUENCY'),
                      const SizedBox(height: 10),
                      SegmentedButton<HabitFrequency>(
                        showSelectedIcon: false,
                        segments: const [
                          ButtonSegment(
                            value: HabitFrequency.daily,
                            label: Text('Daily'),
                          ),
                          ButtonSegment(
                            value: HabitFrequency.weekdays,
                            label: Text('Days'),
                          ),
                          ButtonSegment(
                            value: HabitFrequency.weeklyTarget,
                            label: Text('Weekly'),
                          ),
                        ],
                        selected: {_frequency},
                        onSelectionChanged: (s) =>
                            setState(() => _frequency = s.first),
                      ),
                      if (_frequency == HabitFrequency.weekdays) ...[
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: List.generate(7, (idx) {
                            const labels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
                            final dayNum = idx + 1;
                            final selected = _targetDays.contains(dayNum);
                            return InkWell(
                              onTap: () {
                                setState(() {
                                  if (selected && _targetDays.length > 1) {
                                    _targetDays.remove(dayNum);
                                  } else {
                                    _targetDays.add(dayNum);
                                  }
                                });
                              },
                              borderRadius: BorderRadius.circular(999),
                              child: AnimatedContainer(
                                duration: const Duration(milliseconds: 160),
                                width: 40,
                                height: 40,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: selected
                                      ? context.monoInk
                                      : context.monoSurface,
                                  border: Border.all(
                                    color: selected
                                        ? context.monoInk
                                        : context.monoBorder,
                                  ),
                                ),
                                child: Text(
                                  labels[idx],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: selected
                                        ? context.monoBg
                                        : context.monoInk,
                                  ),
                                ),
                              ),
                            );
                          }),
                        ),
                      ],
                      if (_frequency == HabitFrequency.weeklyTarget) ...[
                        const SizedBox(height: 12),
                        _StepperRow(
                          label: 'Times per week',
                          value: '$_weeklyTarget×',
                          onMinus: _weeklyTarget > 1
                              ? () => setState(() => _weeklyTarget--)
                              : null,
                          onPlus: _weeklyTarget < 7
                              ? () => setState(() => _weeklyTarget++)
                              : null,
                        ),
                      ],
                      const SizedBox(height: 22),
                      _SectionLabel('DAILY GOAL'),
                      const SizedBox(height: 10),
                      _StepperRow(
                        label: _goalTarget == 1 ? 'Simple check-off' : 'Target count',
                        value: '$_goalTarget',
                        onMinus: _goalTarget > 1
                            ? () => setState(() => _goalTarget--)
                            : null,
                        onPlus: _goalTarget < 99
                            ? () => setState(() => _goalTarget++)
                            : null,
                      ),
                      if (_goalTarget > 1) ...[
                        const SizedBox(height: 10),
                        TextFormField(
                          controller: _unitCtrl,
                          decoration: const InputDecoration(
                            hintText: 'Unit (e.g. glasses, pages, minutes)',
                          ),
                        ),
                      ],
                      const SizedBox(height: 22),
                      _SectionLabel('REMINDER'),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: context.monoSurface,
                          borderRadius: BorderRadius.circular(MonoRadius.md),
                          border: Border.all(color: context.monoBorder),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.notifications_none_rounded,
                              size: 20,
                              color: context.monoInk,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: InkWell(
                                onTap: _reminderEnabled ? _pickTime : null,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Daily reminder',
                                      style: Theme.of(context).textTheme.titleMedium,
                                    ),
                                    Text(
                                      _reminderEnabled
                                          ? _reminderTime.format(context)
                                          : 'Off',
                                      style: Theme.of(context).textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Switch(
                              value: _reminderEnabled,
                              onChanged: (v) =>
                                  setState(() => _reminderEnabled = v),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 14, 20, 18),
                  child: SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _submit,
                      child: Text(isEditing ? 'Save changes' : 'Create habit'),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium,
    );
  }
}

class _MonoChip extends StatelessWidget {
  const _MonoChip({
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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? context.monoInk : context.monoSurface,
          borderRadius: BorderRadius.circular(MonoRadius.pill),
          border: Border.all(
            color: selected ? context.monoInk : context.monoBorder,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: selected ? context.monoBg : context.monoInk,
          ),
        ),
      ),
    );
  }
}

class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.onMinus,
    required this.onPlus,
  });

  final String label;
  final String value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: context.monoSurface,
        borderRadius: BorderRadius.circular(MonoRadius.md),
        border: Border.all(color: context.monoBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.titleMedium),
          ),
          IconButton.outlined(
            onPressed: onMinus,
            icon: const Icon(Icons.remove_rounded, size: 18),
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            padding: EdgeInsets.zero,
          ),
          SizedBox(
            width: 48,
            child: Text(
              value,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
            ),
          ),
          IconButton.outlined(
            onPressed: onPlus,
            icon: const Icon(Icons.add_rounded, size: 18),
            constraints: const BoxConstraints.tightFor(width: 36, height: 36),
            padding: EdgeInsets.zero,
          ),
        ],
      ),
    );
  }
}
