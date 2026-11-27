import 'package:flutter/material.dart';

import 'package:tournament_organizer/theme/app_spacing.dart';

enum EntityIconShape { square, circle }

/// The list card used for tournaments, teams and players: a coloured icon
/// tile, a title, an optional subtitle and trailing actions.
class EntityCard extends StatelessWidget {
  const EntityCard({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing = const [],
    this.iconShape = EntityIconShape.square,
    this.onTap,
    this.onLongPress,
  });

  final IconData icon;
  final String title;
  final Widget? subtitle;
  final List<Widget> trailing;
  final EntityIconShape iconShape;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSquare = iconShape == EntityIconShape.square;

    return Card(
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            AppSpacing.md,
            AppSpacing.md,
            AppSpacing.sm,
            AppSpacing.md,
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: isSquare ? colors.primaryContainer : null,
                  shape: isSquare ? BoxShape.rectangle : BoxShape.circle,
                  borderRadius: isSquare
                      ? BorderRadius.circular(AppRadius.md)
                      : null,
                ),
                child: Icon(
                  icon,
                  color: isSquare
                      ? colors.onPrimaryContainer
                      : colors.primaryContainer,
                  size: 28,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.titleMedium,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: AppSpacing.xs),
                      DefaultTextStyle.merge(
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                        child: IconTheme.merge(
                          data: IconThemeData(
                            size: 16,
                            color: colors.onSurfaceVariant,
                          ),
                          child: subtitle!,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              ...trailing,
            ],
          ),
        ),
      ),
    );
  }
}
