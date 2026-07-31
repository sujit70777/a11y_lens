import 'package:flutter_a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const walker = SemanticsTreeWalker();
  const rule = SemanticLabelRule();

  testWidgets('flags an interactive node with no label, value, or tooltip', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GestureDetector(
            onTap: () {},
            child: const SizedBox(width: 48, height: 48),
          ),
        ),
      ),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    final violations = rule.check(nodes);

    expect(violations, isNotEmpty);
    expect(violations.first.ruleId, 'semantic-label');
    expect(violations.first.severity, A11ySeverity.error);
  });

  testWidgets('does not flag a labeled interactive node', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Semantics(
            label: 'submit',
            button: true,
            child: GestureDetector(
              onTap: () {},
              child: const SizedBox(width: 48, height: 48),
            ),
          ),
        ),
      ),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(nodes), isEmpty);
  });

  testWidgets('does not flag a text field even without a label', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: TextField())),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(nodes), isEmpty);
  });

  testWidgets('does not flag non-interactive text', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: Text('just some text'))),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(nodes), isEmpty);
  });
}
