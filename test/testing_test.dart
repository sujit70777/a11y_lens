import 'package:flutter_a11y_lens/testing.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _violatingApp() {
  return MaterialApp(
    home: Scaffold(
      body: Container(
        color: Colors.white,
        child: const Text(
          'low contrast',
          style: TextStyle(color: Color(0xFFDDDDDD)),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('passes silently for a clean tree', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SizedBox())),
    );

    await expectNoA11yViolations(tester);
  });

  testWidgets('fails with a TestFailure listing violations', (tester) async {
    await tester.pumpWidget(_violatingApp());

    await expectLater(
      () => expectNoA11yViolations(tester),
      throwsA(
        isA<TestFailure>().having(
          (e) => e.message,
          'message',
          contains('contrast'),
        ),
      ),
    );
  });

  testWidgets('scopes to finder when one is given', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Column(
            children: [
              Container(
                key: const Key('clean'),
                color: Colors.white,
                child: const Text(
                  'fine',
                  style: TextStyle(color: Colors.black),
                ),
              ),
              Container(
                key: const Key('dirty'),
                color: Colors.white,
                child: const Text(
                  'low contrast',
                  style: TextStyle(color: Color(0xFFDDDDDD)),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    await expectNoA11yViolations(
      tester,
      finder: find.byKey(const Key('clean')),
    );

    await expectLater(
      () => expectNoA11yViolations(
        tester,
        finder: find.byKey(const Key('dirty')),
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('minimumSeverity filters out lower-severity violations', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GestureDetector(
            onTap: () {},
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      ),
    );

    // TapTargetSizeRule violations are A11ySeverity.warning, so raising the
    // bar to error-only leaves nothing to fail on.
    await expectNoA11yViolations(
      tester,
      rules: const [TapTargetSizeRule()],
      semanticsRules: const [],
      minimumSeverity: A11ySeverity.error,
      finder: find.byType(Scaffold),
    );

    await expectLater(
      () => expectNoA11yViolations(
        tester,
        rules: const [TapTargetSizeRule()],
        semanticsRules: const [],
        minimumSeverity: A11ySeverity.warning,
        finder: find.byType(Scaffold),
      ),
      throwsA(isA<TestFailure>()),
    );
  });

  testWidgets('a baseline suppresses already-known violations', (tester) async {
    await tester.pumpWidget(_violatingApp());
    final baseline = A11yReport.generate(tester.element(find.byType(Scaffold)));

    // Every violation already present in the baseline should be suppressed.
    await expectNoA11yViolations(tester, baseline: baseline);
  });
}
