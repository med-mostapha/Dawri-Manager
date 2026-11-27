import 'package:flutter/material.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';

/// Pill with a coloured dot: green "Finished" or neutral "Scheduled".
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.finished, this.label});

  final bool finished;

  /// Overrides the default "Finished" / "Scheduled" text
  /// (e.g. "Completed" / "Upcoming" for a whole round).
  final String? label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final status = context.statusColors;
    final color = finished ? status.finished : status.scheduled;
    final background = finished
        ? status.finished.withValues(alpha: 0.12)
        : theme.colorScheme.surfaceContainerHighest;
    final text =
        label ?? (finished ? S.of(context).finished : S.of(context).scheduled);

    return DecoratedBox(
      decoration: ShapeDecoration(
        color: background,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(
          horizontal: AppSpacing.sm,
          vertical: 2,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Text(
                text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelSmall?.copyWith(color: color),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
