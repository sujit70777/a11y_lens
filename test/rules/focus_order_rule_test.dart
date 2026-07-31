import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _tappableBox(String label) {
  return Semantics(
    label: label,
    button: true,
    child: GestureDetector(
      onTap: () {},
      child: const SizedBox(width: 48, height: 48),
    ),
  );
}

void main() {
  const walker = SemanticsTreeWalker();
  const rule = FocusOrderRule();

  testWidgets('does not flag siblings built and laid out left-to-right', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            mainAxisSize: MainAxisSize.min,
            children: [_tappableBox('first'), _tappableBox('second')],
          ),
        ),
      ),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(nodes), isEmpty);
  });

  testWidgets(
    'flags siblings whose build/traversal order contradicts their visual '
    'left-to-right position',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Stack(
              children: [
                // Built (and thus traversed) first, but placed visually on
                // the right.
                const Positioned(
                  left: 200,
                  top: 0,
                  child: _NamedTappable('right'),
                ),
                // Built second, but placed visually on the left.
                const Positioned(
                  left: 0,
                  top: 0,
                  child: _NamedTappable('left'),
                ),
              ],
            ),
          ),
        ),
      );

      final nodes = walker.walk(tester.element(find.byType(Scaffold)));
      final violations = rule.check(nodes);

      expect(violations, isNotEmpty);
      expect(violations.first.ruleId, 'focus-order');
      expect(violations.first.severity, A11ySeverity.warning);
    },
  );

  testWidgets('ignores a lone interactive child', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: Scaffold(body: _tappableBox('only'))),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    expect(rule.check(nodes), isEmpty);
  });
}

class _NamedTappable extends StatelessWidget {
  const _NamedTappable(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: label,
      button: true,
      child: GestureDetector(
        onTap: () {},
        child: const SizedBox(width: 48, height: 48),
      ),
    );
  }
}
