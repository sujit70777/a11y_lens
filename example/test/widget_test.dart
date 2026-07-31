import 'package:a11y_lens_example/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_a11y_lens/testing.dart';

void main() {
  testWidgets('renders the check-for-violations button', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const MyApp());

    // The button is now below four demo cards in a ListView, so it isn't
    // built until scrolled into view.
    await tester.scrollUntilVisible(find.text('Check for violations'), 300);
    expect(find.text('Check for violations'), findsOneWidget);
  });

  testWidgets('the fixed toggle actually removes the violations', (
    tester,
  ) async {
    await tester.pumpWidget(const MyApp());
    final demo = find.byKey(const Key('a11yDemo'));

    // Before: deliberate violations present.
    await expectLater(
      () => expectNoA11yViolations(tester, finder: demo),
      throwsA(isA<TestFailure>()),
    );

    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();

    // After: same screen, fixed.
    await expectNoA11yViolations(tester, finder: demo);
  });
}
