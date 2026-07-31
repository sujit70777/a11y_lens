import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const walker = ElementTreeWalker();
  const rule = ContrastRule();

  testWidgets('flags low-contrast text on a Container background', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Container(
            color: Colors.white,
            child: const Text(
              'hard to read',
              style: TextStyle(color: Color(0xFFCCCCCC)),
            ),
          ),
        ),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    final violations = rule.check(elements);

    expect(violations, isNotEmpty);
    expect(violations.single.ruleId, 'contrast');
    expect(violations.single.severity, A11ySeverity.error);
    expect(violations.single.bounds, isNotNull);
  });

  testWidgets('does not flag high-contrast text on a Container background', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Container(
            color: Colors.white,
            child: const Text(
              'easy to read',
              style: TextStyle(color: Colors.black),
            ),
          ),
        ),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(elements), isEmpty);
  });

  testWidgets('finds the background through ColoredBox', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: ColoredBox(
            color: Colors.white,
            child: Text(
              'low contrast',
              style: TextStyle(color: Color(0xFFDDDDDD)),
            ),
          ),
        ),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(elements), isNotEmpty);
  });

  testWidgets('skips text when no ancestor background is found', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Text(
          'no background info',
          style: TextStyle(color: Color(0xFFDDDDDD)),
        ),
      ),
    );

    final elements = walker.walk(
      tester.element(find.byType(MaterialApp)),
    );
    expect(rule.check(elements), isEmpty);
  });

  testWidgets('large bold text uses the lower large-text threshold', (
    tester,
  ) async {
    // ~3.45:1 against white — fails the 4.5:1 normal-text minimum but
    // passes the 3:1 large-text minimum.
    const marginalColor = Color(0xFF8A8A8A);
    final ratio = ColorContrast.contrastRatio(marginalColor, Colors.white);
    expect(ratio, greaterThanOrEqualTo(ColorContrast.aaLargeText));
    expect(ratio, lessThan(ColorContrast.aaNormalText));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Container(
            color: Colors.white,
            child: const Text(
              'large bold',
              style: TextStyle(
                color: marginalColor,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );

    final elements = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(elements), isEmpty);
  });
}
