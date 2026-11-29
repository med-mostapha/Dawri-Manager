import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:tournament_organizer/generated/l10n.dart';
import 'package:tournament_organizer/theme/app_spacing.dart';
import 'package:tournament_organizer/utils/user_storage.dart';
import 'package:tournament_organizer/widgets/language_menu_button.dart';

/// Shown on the very first launch only: three pages explaining the app,
/// then one asking for the user's name.
///
/// [onFinished] receives the trimmed name; the caller saves it and opens
/// Home.
class OnboardingPage extends StatefulWidget {
  const OnboardingPage({
    super.key,
    required this.onFinished,
    required this.onLanguageChanged,
  });

  final Future<void> Function(String name) onFinished;
  final ValueChanged<Locale> onLanguageChanged;

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  static const _pageCount = 4;
  static const _namePage = _pageCount - 1;
  static const _pageDuration = Duration(milliseconds: 300);

  final _pageController = PageController();
  final _nameController = TextEditingController();
  final _nameFocus = FocusNode();

  int _page = 0;
  String? _nameError;
  bool _isSaving = false;

  bool get _onNamePage => _page == _namePage;

  @override
  void dispose() {
    _pageController.dispose();
    _nameController.dispose();
    _nameFocus.dispose();
    super.dispose();
  }

  void _goTo(int page) {
    FocusScope.of(context).unfocus();
    _pageController.animateToPage(
      page,
      duration: _pageDuration,
      curve: Curves.easeOutCubic,
    );
  }

  Future<void> _finish() async {
    final name = _nameController.text.trim();

    if (name.isEmpty) {
      setState(() => _nameError = S.of(context).userNameRequired);
      _nameFocus.requestFocus();
      return;
    }

    setState(() => _isSaving = true);
    await widget.onFinished(name);

    // On success the app replaces this page with Home.
    if (!mounted) return;
    setState(() => _isSaving = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context);

    final pages = [
      _IntroPage(
        key: const ValueKey('onboardingWelcome'),
        icon: Icons.stadium_outlined,
        title: s.onboardingWelcomeTitle,
        body: s.onboardingWelcomeBody,
      ),
      _IntroPage(
        key: const ValueKey('onboardingFormats'),
        icon: Icons.account_tree_outlined,
        title: s.onboardingFormatsTitle,
        body: s.onboardingFormatsBody,
      ),
      _IntroPage(
        key: const ValueKey('onboardingStats'),
        icon: Icons.leaderboard_outlined,
        title: s.onboardingStatsTitle,
        body: s.onboardingStatsBody,
      ),
      _IntroPage(
        key: const ValueKey('onboardingName'),
        icon: Icons.person_outline_rounded,
        title: s.onboardingNameTitle,
        body: s.onboardingNameBody,
        child: TextField(
          key: const ValueKey('onboardingNameField'),
          controller: _nameController,
          focusNode: _nameFocus,
          enabled: !_isSaving,
          inputFormatters: [
            LengthLimitingTextInputFormatter(UserStorage.maxNameLength),
          ],
          textCapitalization: TextCapitalization.words,
          textInputAction: TextInputAction.done,
          decoration: InputDecoration(
            labelText: s.yourName,
            prefixIcon: const Icon(Icons.badge_outlined),
            errorText: _nameError,
          ),
          onChanged: (value) {
            if (_nameError != null && value.trim().isNotEmpty) {
              setState(() => _nameError = null);
            }
          },
          onSubmitted: (_) => _finish(),
        ),
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.transparent,
        actions: [
          LanguageMenuButton(onLanguageChanged: widget.onLanguageChanged),
          // Skip goes to the name page: the name is still asked once.
          if (!_onNamePage)
            TextButton(
              key: const ValueKey('onboardingSkip'),
              onPressed: () => _goTo(_namePage),
              child: Text(s.onboardingSkip),
            ),
          const SizedBox(width: AppSpacing.sm),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (page) {
                  setState(() => _page = page);
                  if (page == _namePage) _nameFocus.requestFocus();
                },
                children: pages,
              ),
            ),
            _PageDots(count: _pageCount, current: _page),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.md,
                AppSpacing.lg,
              ),
              child: Row(
                children: [
                  if (_page > 0)
                    TextButton(
                      key: const ValueKey('onboardingBack'),
                      onPressed: _isSaving ? null : () => _goTo(_page - 1),
                      child: Text(s.onboardingBack),
                    ),
                  const Spacer(),
                  FilledButton(
                    key: const ValueKey('onboardingNext'),
                    onPressed: _isSaving
                        ? null
                        : _onNamePage
                        ? _finish
                        : () => _goTo(_page + 1),
                    child: _isSaving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(
                            _onNamePage ? s.onboardingStart : s.onboardingNext,
                          ),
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

/// A large icon in a brand-green circle, a title, a text and an optional
/// [child] (the name field).
class _IntroPage extends StatelessWidget {
  const _IntroPage({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.child,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.lg),
                child: Icon(icon, size: 72, color: colors.onPrimaryContainer),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Text(
              title,
              style: theme.textTheme.headlineSmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              body,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            if (child != null) ...[
              const SizedBox(height: AppSpacing.lg),
              child!,
            ],
          ],
        ),
      ),
    );
  }
}

/// One dot per page; the current one is wider and green.
class _PageDots extends StatelessWidget {
  const _PageDots({required this.count, required this.current});

  final int count;
  final int current;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Semantics(
      label: S.of(context).onboardingPageLabel(current + 1, count),
      child: ExcludeSemantics(
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < count; i++)
              AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xs),
                width: i == current ? AppSpacing.lg : AppSpacing.sm,
                height: AppSpacing.sm,
                decoration: BoxDecoration(
                  color: i == current ? colors.primary : colors.outlineVariant,
                  borderRadius: BorderRadius.circular(AppRadius.sm),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
