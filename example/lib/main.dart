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
                  GestureDetector(
                    onTap: () {},
                    child: const SizedBox(
                      width: 20,
                      height: 20,
                      child: ColoredBox(color: Colors.red),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      const walker = ElementTreeWalker();
                      final elements = walker.walk(context);
                      final violations = [
                        ...const ContrastRule().check(elements),
                        ...const TapTargetSizeRule().check(elements),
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
