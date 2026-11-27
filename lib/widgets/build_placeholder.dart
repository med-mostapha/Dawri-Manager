import 'package:flutter/material.dart';

import 'package:tournament_organizer/widgets/empty_state.dart';

/// Kept for the pages that still use it; new code uses [EmptyState].
class BuildPlaceholder extends StatelessWidget {
  final IconData icon;
  final String message;

  const BuildPlaceholder({
    super.key,
    required this.icon,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    return EmptyState(icon: icon, title: message);
  }
}
