import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const walker = ElementTreeWalker();
  const rule = TapTargetSizeRule();

  testWidgets('flags a GestureDetector smaller than 48x48', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: GestureDetector(
              onTap: () {},
              child: const SizedBox(width: 24, height: 24),
            ),
          ),
        ),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    final violations = rule.check(elements);

    expect(violations, isNotEmpty);
    expect(violations.single.ruleId, 'tap-target-size');
    expect(violations.single.severity, A11ySeverity.warning);
    expect(violations.single.bounds!.width, 24);
  });

  testWidgets('does not flag a GestureDetector at 48x48', (tester) async {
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

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(elements), isEmpty);
  });

  testWidgets('flags an IconButton with a shrunk tap target', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: IconButton(
            iconSize: 16,
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            onPressed: () {},
            icon: const Icon(Icons.close),
          ),
        ),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(elements), isNotEmpty);
  });

  testWidgets('ignores non-interactive widgets entirely', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SizedBox(width: 10, height: 10)),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(elements), isEmpty);
  });

  testWidgets('a custom minimumSize is honored', (tester) async {
    const strict = TapTargetSizeRule(minimumSize: 60);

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

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(strict.check(elements), isNotEmpty);
  });
}
