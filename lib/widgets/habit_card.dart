import 'package:material_ui/material_ui.dart';
import '../models/habit.dart';
import '../models/habit_stats.dart';
import '../theme/mono_theme.dart';

class HabitCard extends StatelessWidget {
  const HabitCard({
    super.key,
    required this.habit,
    required this.date,
    required this.onToggle,
    required this.onIncrement,
    required this.onDecrement,
    required this.onOpenDetail,
  });

  final Habit habit;
  final DateTime date;
  final VoidCallback onToggle;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;
  final VoidCallback onOpenDetail;

  @override
  Widget build(BuildContext context) {
    final completed = habit.isCompletedOn(date);
    final progress = habit.progressOn(date);
    final fraction = habit.completionFractionOn(date);
    final streak = HabitStats.currentStreak(habit);

    final bg = completed ? context.monoSurface : context.monoSurfaceElevated;
    final border = completed ? context.monoInk.withValues(alpha: 0.25) : context.monoBorder;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(MonoRadius.lg),
        border: Border.all(color: border, width: 1),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(MonoRadius.lg),
          onTap: onOpenDetail,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            child: Column(
              children: [
                Row(
                  children: [
                    // Monochrome icon tile
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 220),
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: completed
                            ? context.monoInk
                            : context.monoSurfaceMuted,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        habit.icon,
                        size: 21,
                        color: completed ? context.monoBg : context.monoInk,
                      ),
                    ),
                    const SizedBox(width: 14),
                    // Title and metadata
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            habit.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  decoration: completed
                                      ? TextDecoration.lineThrough
                                      : TextDecoration.none,
                                  decorationColor: context.monoInkMuted,
                                  color: completed
                                      ? context.monoInkSecondary
                                      : context.monoInk,
                                ),
                          ),
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              if (habit.isCountBased) ...[
                                Text(
                                  '$progress / ${habit.goalTarget}${habit.goalUnit.isEmpty ? '' : ' ${habit.goalUnit}'}',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: completed
                                            ? context.monoInkSecondary
                                            : context.monoInk,
                                      ),
                                ),
                                Text(
                                  '  ·  ',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                              Text(
                                habit.category.label,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              if (streak > 0) ...[
                                Text(
                                  '  ·  ',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                                Icon(
                                  Icons.local_fire_department_outlined,
                                  size: 13,
                                  color: context.monoInkSecondary,
                                ),
                                const SizedBox(width: 2),
                                Text(
                                  habit.frequency == HabitFrequency.weeklyTarget
                                      ? '${streak}w'
                                      : '${streak}d',
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: context.monoInkSecondary,
                                      ),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Interactive checkbox / completion button
                    Semantics(
                      button: true,
                      label: completed
                          ? 'Mark ${habit.name} incomplete'
                          : 'Complete ${habit.name}',
                      child: InkResponse(
                        onTap: onToggle,
                        radius: 26,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: Curves.easeOutBack,
                          width: 32,
                          height: 32,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: completed
                                ? context.monoInk
                                : Colors.transparent,
                            border: Border.all(
                              color: completed
                                  ? context.monoInk
                                  : context.monoBorderStrong,
                              width: 1.8,
                            ),
                          ),
                          child: AnimatedScale(
                            scale: completed ? 1 : 0,
                            duration: const Duration(milliseconds: 200),
                            curve: Curves.easeOutBack,
                            child: Icon(
                              Icons.check_rounded,
                              size: 18,
                              color: context.monoBg,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (habit.isCountBased) ...[
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(MonoRadius.pill),
                          child: LinearProgressIndicator(
                            value: fraction,
                            minHeight: 5,
                            backgroundColor: context.monoSurfaceMuted,
                            valueColor: AlwaysStoppedAnimation(context.monoInk),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      _StepMiniButton(
                        icon: Icons.remove_rounded,
                        label: 'Decrease ${habit.name}',
                        onTap: progress > 0 ? onDecrement : null,
                      ),
                      const SizedBox(width: 6),
                      _StepMiniButton(
                        icon: Icons.add_rounded,
                        label: 'Increase ${habit.name}',
                        onTap: onIncrement,
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepMiniButton extends StatelessWidget {
  const _StepMiniButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return Semantics(
      button: true,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 30,
          height: 30,
          decoration: BoxDecoration(
            color: enabled ? context.monoSurfaceMuted : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: enabled ? context.monoBorder : context.monoBorder.withValues(alpha: 0.5),
            ),
          ),
          child: Icon(
            icon,
            size: 16,
            color: enabled ? context.monoInk : context.monoInkMuted,
          ),
        ),
      ),
    );
  }
}
