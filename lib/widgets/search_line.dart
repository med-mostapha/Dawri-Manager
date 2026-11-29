import 'package:flutter/material.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';

/// A line of text with a 🔍 button at its end. Tapping the button turns
/// the whole line into a search field (plus optional [actions] such as a
/// sort menu, and a ✕ button that closes it again).
///
/// The parent owns the state: it passes [open], the [controller] and
/// reacts to [onToggle] / [onChanged].
class SearchLine extends StatelessWidget {
  const SearchLine({
    super.key,
    required this.open,
    required this.label,
    required this.hintText,
    required this.controller,
    required this.focusNode,
    required this.onChanged,
    required this.onToggle,
    this.actions = const [],
    this.fieldKey,
    this.toggleKey,
  });

  final bool open;

  /// Shown while the search is closed (e.g. a hint or the team name).
  final Widget label;
  final String hintText;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ValueChanged<String> onChanged;
  final VoidCallback onToggle;
  final List<Widget> actions;
  final Key? fieldKey;

  /// Key of the 🔍 / ✕ button (the same key in both states).
  final Key? toggleKey;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: Durations.medium2,
      reverseDuration: Durations.short4,
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      layoutBuilder: (current, previous) => Stack(
        alignment: AlignmentDirectional.centerStart,
        children: [...previous, ?current],
      ),
      transitionBuilder: (child, animation) => FadeTransition(
        opacity: animation,
        child: SizeTransition(
          sizeFactor: animation,
          alignment: AlignmentDirectional.centerStart,
          child: child,
        ),
      ),
      child: open ? _buildField(context) : _buildLabel(context),
    );
  }

  Widget _buildLabel(BuildContext context) {
    return Row(
      key: const ValueKey('searchLineClosed'),
      children: [
        Expanded(child: label),
        IconButton(
          key: toggleKey,
          tooltip: hintText,
          onPressed: onToggle,
          icon: const Icon(Icons.search),
        ),
      ],
    );
  }

  Widget _buildField(BuildContext context) {
    final s = S.of(context);
    final colors = Theme.of(context).colorScheme;

    return Row(
      key: const ValueKey('searchLineOpen'),
      children: [
        Expanded(
          child: ListenableBuilder(
            listenable: controller,
            builder: (context, _) => TextField(
              key: fieldKey,
              controller: controller,
              focusNode: focusNode,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: onChanged,
              decoration: InputDecoration(
                hintText: hintText,
                prefixIcon: const Icon(Icons.search),
                suffixIcon: controller.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: s.clearSearch,
                        icon: const Icon(Icons.backspace_outlined),
                        onPressed: () {
                          controller.clear();
                          onChanged('');
                        },
                      ),
                isDense: true,
                filled: true,
                fillColor: colors.surfaceContainerHighest,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        ...actions,
        IconButton(
          key: toggleKey,
          tooltip: s.closeSearch,
          onPressed: onToggle,
          icon: const Icon(Icons.close),
        ),
      ],
    );
  }
}
