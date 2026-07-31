import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';

void main() {
  // Wrapping the app in A11yLensOverlay is all it takes: it walks the tree
  // after every frame and draws an outline over anything the rules below
  // flag. Tap an outline to see the rule, message, and suggested fix.
  runApp(const A11yLensOverlay(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('a11y_lens example')),
        body: Builder(
          builder: (context) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Deliberate violations for the rules below to catch.
                  Container(
                    color: Colors.white,
                    padding: const EdgeInsets.all(16),
                    child: const Text(
                      'low contrast text',
                      style: TextStyle(color: Color(0xFFDDDDDD)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Too small (TapTargetSizeRule) and has no Semantics
                  // wrapper, so it's also missing a label (SemanticLabelRule).
                  GestureDetector(
                    onTap: () {},
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: ColoredBox(color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 16),
                  // Built (and thus traversed) right-then-left, but laid out
                  // left-then-right — FocusOrderRule catches the mismatch.
                  SizedBox(
                    width: 116,
                    height: 48,
                    child: Stack(
                      children: [
                        Positioned(
                          left: 68,
                          child: _labeledTapTarget('B (built first)'),
                        ),
                        Positioned(
                          left: 0,
                          child: _labeledTapTarget('A (built second)'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      const walker = ElementTreeWalker();
                      final elements = walker.walk(context);
                      const semanticsWalker = SemanticsTreeWalker();
                      final semanticsNodes = semanticsWalker.walk(context);

                      final violations = [
                        ...const ContrastRule().check(elements),
                        ...const TapTargetSizeRule().check(elements),
                        ...const SemanticLabelRule().check(semanticsNodes),
                        ...const FocusOrderRule().check(semanticsNodes),
                      ];
                      debugPrint(
                        'a11y_lens: walked ${elements.length} elements, '
                        'found ${violations.length} violations',
                      );
                      for (final violation in violations) {
                        debugPrint('  - $violation: ${violation.message}');
                      }
                    },
                    child: const Text('Check for violations'),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

Widget _labeledTapTarget(String label) {
  return Semantics(
    label: label,
    button: true,
    child: GestureDetector(
      onTap: () {},
      child: const SizedBox(
        width: 48,
        height: 48,
        child: ColoredBox(color: Colors.blue),
      ),
    ),
  );
}
