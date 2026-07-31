import 'dart:convert';

import 'package:flutter_a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _appWithViolations() {
  return MaterialApp(
    home: Scaffold(
      body: Column(
        children: [
          Container(
            color: Colors.white,
            child: const Text(
              'low contrast',
              style: TextStyle(color: Color(0xFFDDDDDD)),
            ),
          ),
          GestureDetector(
            onTap: () {},
            child: const SizedBox(width: 20, height: 20),
          ),
        ],
      ),
    ),
  );
}

void main() {
  testWidgets('generate() finds element- and semantics-based violations', (
    tester,
  ) async {
    await tester.pumpWidget(_appWithViolations());

    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    expect(report.hasViolations, isTrue);
    expect(report.hasErrors, isTrue); // contrast is an error
    expect(
      report.violations.map((v) => v.ruleId),
      containsAll(<String>['contrast', 'tap-target-size', 'semantic-label']),
    );
  });

  testWidgets('an empty tree produces an empty report', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );

    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    expect(report.hasViolations, isFalse);
    expect(report.hasErrors, isFalse);
    expect(report.countBySeverity(A11ySeverity.error), 0);
  });

  testWidgets('toJson/fromJson round-trips the violation list', (tester) async {
    await tester.pumpWidget(_appWithViolations());
    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    final roundTripped = A11yReport.fromJson(report.toJson());

    expect(roundTripped.violations.toSet(), report.violations.toSet());
    expect(roundTripped.generatedAt, report.generatedAt);
  });

  testWidgets('toJsonString() produces parseable JSON', (tester) async {
    await tester.pumpWidget(_appWithViolations());
    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    final decoded = jsonDecode(report.toJsonString()) as Map<String, Object?>;

    expect(decoded['violationCount'], report.violations.length);
  });

  testWidgets('toMarkdown() reports no violations for a clean tree', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );
    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    expect(report.toMarkdown(), contains('No violations found'));
  });

  testWidgets('toMarkdown() lists each violation and a summary count', (
    tester,
  ) async {
    await tester.pumpWidget(_appWithViolations());
    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    final markdown = report.toMarkdown();

    expect(markdown, contains('${report.violations.length} violation(s)'));
    expect(markdown, contains('contrast'));
  });

  testWidgets('newViolationsComparedTo itself is empty', (tester) async {
    await tester.pumpWidget(_appWithViolations());
    final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

    expect(report.newViolationsComparedTo(report), isEmpty);
  });

  testWidgets(
    'newViolationsComparedTo a smaller baseline returns only the addition',
    (tester) async {
      await tester.pumpWidget(_appWithViolations());
      final full = A11yReport.generate(tester.element(find.byType(Scaffold)));

      final baseline = A11yReport(
        violations: [full.violations.firstWhere((v) => v.ruleId == 'contrast')],
        generatedAt: full.generatedAt,
      );

      final newViolations = full.newViolationsComparedTo(baseline);

      expect(newViolations, isNotEmpty);
      expect(newViolations.map((v) => v.ruleId), isNot(contains('contrast')));
    },
  );

  testWidgets(
    'newViolationsComparedTo ignores bounds differences between runs',
    (tester) async {
      await tester.pumpWidget(_appWithViolations());
      final report = A11yReport.generate(tester.element(find.byType(Scaffold)));

      // Simulate a baseline captured at a different viewport: same rule,
      // widget, and message, but a different Rect.
      final shiftedBaseline = A11yReport(
        violations: [
          for (final v in report.violations)
            A11yViolation(
              ruleId: v.ruleId,
              message: v.message,
              severity: v.severity,
              widgetType: v.widgetType,
              bounds: v.bounds?.translate(500, 500),
              suggestedFix: v.suggestedFix,
            ),
        ],
        generatedAt: report.generatedAt,
      );

      expect(report.newViolationsComparedTo(shiftedBaseline), isEmpty);
    },
  );
}
