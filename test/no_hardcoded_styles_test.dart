import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// L8 guard: colours and font sizes come from the theme (lib/theme/), never
/// from values written in pages or widgets. A dark theme or a design change
/// then needs no edits outside lib/theme/.
///
/// Allowed: `Colors.transparent` (not a colour choice). Comments are ignored.
void main() {
  final rules = <String, RegExp>{
    'Colors.<name> (use Theme.of(context).colorScheme or context.statusColors)':
        RegExp(r'\bColors\.(?!transparent\b)\w+'),
    'Color(0x...) (add a role to lib/theme/app_colors.dart)': RegExp(
      r'\bColor\(',
    ),
    'Color.fromARGB/fromRGBO (add a role to lib/theme/app_colors.dart)': RegExp(
      r'\bColor\.from',
    ),
    'fontSize: (use a Theme.of(context).textTheme style)': RegExp(
      r'\bfontSize\s*:',
    ),
  };

  /// Files that may define colours and sizes.
  bool isExempt(String path) =>
      path.startsWith('lib/theme/') || path.startsWith('lib/generated/');

  /// The code part of a line, without a trailing `// comment`.
  String codeOf(String line) {
    final trimmed = line.trimLeft();
    if (trimmed.startsWith('//')) return '';
    final comment = line.indexOf(' //');
    return comment == -1 ? line : line.substring(0, comment);
  }

  test('no hard-coded colours or font sizes outside lib/theme/', () {
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .where((f) => !isExempt(f.path.replaceAll(r'\', '/')));

    expect(files, isNotEmpty);

    final problems = <String>[];

    for (final file in files) {
      final lines = file.readAsLinesSync();

      for (var i = 0; i < lines.length; i++) {
        final code = codeOf(lines[i]);

        rules.forEach((rule, pattern) {
          if (pattern.hasMatch(code)) {
            problems.add(
              '${file.path}:${i + 1}: $rule\n    ${lines[i].trim()}',
            );
          }
        });
      }
    }

    expect(problems, isEmpty, reason: problems.join('\n'));
  });

  test('the guard really catches each rule (self-check)', () {
    const samples = {
      'color: Colors.red,': true,
      'color: Colors.grey.shade600,': true,
      'color: Colors.transparent,': false,
      'color: Color(0xFFB511CA),': true,
      'color: Color.fromARGB(255, 247, 239, 247),': true,
      'style: TextStyle(fontSize: 16),': true,
      'color: context.statusColors.leaderGold,': false,
      'color: colors.primary,': false,
      '// color: Colors.red,': false,
    };

    samples.forEach((line, shouldMatch) {
      final code = codeOf(line);
      final matches = rules.values.any((rule) => rule.hasMatch(code));
      expect(matches, shouldMatch, reason: line);
    });
  });
}
