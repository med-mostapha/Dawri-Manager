import 'package:flutter/material.dart';

import 'package:tournament_organizer/generated/l10n.dart';

/// The "translate" app bar button: Arabic or English.
///
/// Language names are written in their own language on purpose, so each
/// user finds theirs whatever the current language is.
class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key, required this.onLanguageChanged});

  final ValueChanged<Locale> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: S.of(context).changeLanguage,
      icon: const Icon(Icons.translate),
      onSelected: (language) => onLanguageChanged(Locale(language)),
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'ar', child: Text('العربية')),
        PopupMenuItem(value: 'en', child: Text('English')),
      ],
    );
  }
}
