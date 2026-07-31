import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Widget _lowContrastText({Color color = const Color(0xFFDDDDDD)}) {
  return Container(
    color: Colors.white,
    child: Text('low contrast text', style: TextStyle(color: color)),
  );
}

void main() {
  testWidgets('draws an outline over a violation and shows detail on tap', (
    tester,
  ) async {
    await tester.pumpWidget(
      A11yLensOverlay(
        child: MaterialApp(
          home: Scaffold(
            body: Align(
              alignment: Alignment.topLeft,
              child: _lowContrastText(),
            ),
          ),
        ),
      ),
    );

    // The first walk runs in a post-frame callback and setState()s for the
    // outline to appear, so it takes a second pump to actually show up.
    await tester.pump();
    await tester.pump();

    expect(find.byType(Positioned), findsWidgets);
    expect(find.byIcon(Icons.error), findsNothing);

    await tester.tapAt(tester.getCenter(find.text('low contrast text')));
    await tester.pump();

    expect(find.byIcon(Icons.error), findsOneWidget);
    expect(find.text('contrast'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pump();

    expect(find.byIcon(Icons.error), findsNothing);
  });

  testWidgets('the detail popover survives a re-walk while still open', (
    tester,
  ) async {
    await tester.pumpWidget(
      A11yLensOverlay(
        child: MaterialApp(
          home: Scaffold(body: _lowContrastText()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump();

    await tester.tapAt(tester.getCenter(find.text('low contrast text')));
    await tester.pump();
    expect(find.byIcon(Icons.error), findsOneWidget);

    // Several more frames go by (each triggers another walk producing a
    // fresh A11yViolation instance for the same underlying issue); the
    // popover should stay open rather than auto-closing.
    await tester.pump();
    await tester.pump();
    await tester.pump();

    expect(find.byIcon(Icons.error), findsOneWidget);
  });

  testWidgets('enabled: false renders only the child, with no overlay UI', (
    tester,
  ) async {
    await tester.pumpWidget(
      A11yLensOverlay(
        enabled: false,
        child: MaterialApp(home: Scaffold(body: _lowContrastText())),
      ),
    );

    await tester.pump();
    await tester.pump();

    expect(find.byType(Positioned), findsNothing);
    expect(find.text('low contrast text'), findsOneWidget);
  });

  testWidgets('re-walks after frames so outlines track live app state', (
    tester,
  ) async {
    final showViolation = ValueNotifier<bool>(true);
    addTearDown(showViolation.dispose);

    await tester.pumpWidget(
      A11yLensOverlay(
        child: MaterialApp(
          home: Scaffold(
            body: ValueListenableBuilder<bool>(
              valueListenable: showViolation,
              builder: (context, violating, _) {
                return _lowContrastText(
                  color: violating ? const Color(0xFFDDDDDD) : Colors.black,
                );
              },
            ),
          ),
        ),
      ),
    );

    for (var i = 0; i < 2; i++) {
      await tester.pump();
    }
    expect(find.byType(Positioned), findsWidgets);

    showViolation.value = false;
    for (var i = 0; i < 4; i++) {
      await tester.pump();
    }
    expect(find.byType(Positioned), findsNothing);
  });
}
