import 'package:flutter_a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const walker = ElementTreeWalker();

  testWidgets('captures widget type and global bounds for a laid-out widget', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Align(
            alignment: Alignment.topLeft,
            child: SizedBox(width: 40, height: 20, child: Text('hello')),
          ),
        ),
      ),
    );

    final context = tester.element(find.byType(Scaffold));
    final elements = walker.walk(context);

    expect(elements, isNotEmpty);

    final sizedBox = elements.firstWhere((e) => e.widgetType == SizedBox);
    expect(sizedBox.bounds, isNotNull);
    expect(sizedBox.bounds!.width, 40);
    expect(sizedBox.bounds!.height, 20);
  });

  testWidgets('captures depth increasing with descent', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Padding(padding: EdgeInsets.all(8), child: Text('x')),
        ),
      ),
    );

    final context = tester.element(find.byType(Scaffold));
    final elements = walker.walk(context);

    final byType = <Type, int>{for (final e in elements) e.widgetType: e.depth};

    expect(byType[Padding], isNotNull);
    expect(byType[Text], isNotNull);
    expect(byType[Text]!, greaterThan(byType[Padding]!));
  });

  testWidgets(
    'captures SemanticsProperties from an explicit Semantics widget',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Semantics(
              label: 'submit button',
              button: true,
              child: const SizedBox(width: 48, height: 48),
            ),
          ),
        ),
      );

      final context = tester.element(find.byType(Scaffold));
      final elements = walker.walk(context);

      final semanticsElement = elements.firstWhere(
        (e) => e.widgetType == Semantics,
      );

      expect(semanticsElement.semanticsProperties, isNotNull);
      expect(semanticsElement.semanticsProperties!.label, 'submit button');
      expect(semanticsElement.semanticsProperties!.button, true);
    },
  );

  testWidgets(
    'elements without an explicit Semantics widget have null properties',
    (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: Scaffold(body: Text('plain'))),
      );

      final context = tester.element(find.byType(Scaffold));
      final elements = walker.walk(context);

      final textElement = elements.firstWhere((e) => e.widgetType == Text);
      expect(textElement.semanticsProperties, isNull);
    },
  );
}
