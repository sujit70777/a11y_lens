import 'package:flutter_a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const walker = SemanticsTreeWalker();

  testWidgets(
    'returns an empty snapshot when semantics are not enabled',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('hello'))),
      );

      final nodes = walker.walk(tester.element(find.byType(Scaffold)));
      expect(nodes, isEmpty);
    },
    // testWidgets enables semantics by default; opt out to exercise the
    // "no active SemanticsHandle" path.
    semanticsEnabled: false,
  );

  testWidgets('captures label, tap action, and global rect', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: Semantics(
              label: 'submit',
              button: true,
              child: GestureDetector(
                onTap: () {},
                child: const SizedBox(width: 48, height: 48),
              ),
            ),
          ),
        ),
      ),
    );

    final nodes = walker.walk(tester.element(find.byType(Scaffold)));
    final node = nodes.firstWhere((n) => n.label == 'submit');

    expect(node.isInteractive, isTrue);
    expect(node.rect.width, closeTo(48, 0.5));
    expect(node.rect.height, closeTo(48, 0.5));
    expect(node.rect.left, closeTo(0, 0.5));
    expect(node.rect.top, closeTo(0, 0.5));
  });

  testWidgets('exposes direct children in traversal order', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: 'first',
                button: true,
                child: GestureDetector(
                  onTap: () {},
                  child: const SizedBox(width: 48, height: 48),
                ),
              ),
              Semantics(
                label: 'second',
                button: true,
                child: GestureDetector(
                  onTap: () {},
                  child: const SizedBox(width: 48, height: 48),
                ),
              ),
            ],
          ),
        ),
      ),
    );

    // The shared boundary enclosing both siblings sits above Scaffold
    // (established by MaterialApp/WidgetsApp internals), so scope from the
    // true root rather than Scaffold — matching how a real "check the whole
    // app" caller would use this.
    final nodes = walker.walk(tester.binding.rootElement!);
    final parent = nodes.firstWhere(
      (n) => n.childrenInTraversalOrder.length == 2,
    );

    expect(parent.childrenInTraversalOrder.map((c) => c.label).toList(), [
      'first',
      'second',
    ]);
  });
}
