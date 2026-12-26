import 'package:material_ui/material_ui.dart';
import '../models/habit_stats.dart';
import '../theme/mono_theme.dart';

class MilestoneBadge extends StatelessWidget {
  const MilestoneBadge({
    super.key,
    required this.milestone,
  });

  final Milestone milestone;

  @override
  Widget build(BuildContext context) {
    final unlocked = milestone.unlocked;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: unlocked ? context.monoInk : context.monoSurface,
        borderRadius: BorderRadius.circular(MonoRadius.lg),
        border: Border.all(
          color: unlocked ? context.monoInk : context.monoBorder,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: unlocked
                      ? context.monoBg.withValues(alpha: 0.14)
                      : context.monoSurfaceMuted,
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(
                  milestone.icon,
                  size: 19,
                  color: unlocked ? context.monoBg : context.monoInkMuted,
                ),
              ),
              const Spacer(),
              if (unlocked)
                Icon(
                  Icons.verified_rounded,
                  size: 16,
                  color: context.monoBg,
                )
              else
                Text(
                  '${milestone.current}/${milestone.target}',
                  style: Theme.of(context).textTheme.labelSmall,
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            milestone.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: unlocked ? context.monoBg : context.monoInk,
                ),
          ),
          const SizedBox(height: 2),
          Text(
            milestone.subtitle,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: unlocked
                      ? context.monoBg.withValues(alpha: 0.72)
                      : context.monoInkSecondary,
                ),
          ),
          const Spacer(),
          ClipRRect(
            borderRadius: BorderRadius.circular(MonoRadius.pill),
            child: LinearProgressIndicator(
              value: milestone.progress,
              minHeight: 3,
              backgroundColor: unlocked
                  ? context.monoBg.withValues(alpha: 0.2)
                  : context.monoSurfaceMuted,
              valueColor: AlwaysStoppedAnimation(
                unlocked ? context.monoBg : context.monoInk,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
