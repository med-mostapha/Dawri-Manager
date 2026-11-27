import 'package:flutter/material.dart';
import 'package:tournament_organizer/widgets/scrolling_text.dart';

import 'package:tournament_organizer/theme/app_colors.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';

/// A small stat card: icon, label and value (e.g. "Teams · 6").
/// [highlight] gives the gold "leader" look.
class SummaryCard extends StatelessWidget {
  const SummaryCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.hint,
    this.highlight = false,
  });

  final String label;
  final String value;
  final IconData? icon;

  /// Optional small line under the value (e.g. why there is no value yet).
  final String? hint;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = context.statusColors;

    final foreground = highlight
        ? status.onLeaderContainer
        : colors.onSurfaceVariant;

    return Card(
      color: highlight ? status.leaderContainer : null,
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, color: highlight ? status.leaderGold : colors.primary),
              const SizedBox(height: AppSpacing.xs),
            ],
            Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(color: foreground),
              textAlign: TextAlign.center,
              // Two lines so labels like "Matches played" are never cut off.
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: AppSpacing.xs),
            ScrollingText(
              value,
              style: theme.textTheme.titleLarge?.copyWith(
                color: highlight ? status.onLeaderContainer : colors.onSurface,
              ),
              textAlign: TextAlign.center,
            ),
            if (hint != null) ...[
              const SizedBox(height: AppSpacing.xs),
              Text(
                hint!,
                style: theme.textTheme.labelSmall?.copyWith(color: foreground),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
