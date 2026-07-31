import 'package:flutter/material.dart';
import 'package:flutter_a11y_lens/a11y_lens.dart';

void main() {
  // Wrapping the app in A11yLensOverlay is all it takes: it walks the tree
  // after every frame and draws an outline over anything the rules below
  // flag. Tap an outline to see the rule, message, and suggested fix.
  runApp(const A11yLensOverlay(child: MyApp()));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Flips the demo below between "before" (three deliberate violations, for
  // the overlay/rules to catch) and "after" (the same layout, fixed) — a
  // live before/after comparison you can record straight from this screen.
  bool _fixed = false;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('flutter_a11y_lens example')),
        body: Builder(
          builder: (context) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SwitchListTile(
                    title: const Text('Show fixed version'),
                    subtitle: Text(
                      _fixed
                          ? 'After — no violations below'
                          : 'Before — 3 deliberate violations below',
                    ),
                    value: _fixed,
                    onChanged: (value) => setState(() => _fixed = value),
                  ),
                  const SizedBox(height: 16),
                  // Scoped separately from the switch/button above and below
                  // (both ordinary Material widgets outside this demo's
                  // scope) so a violation check can target just the three
                  // deliberate issues below.
                  Column(
                    key: const Key('a11yDemo'),
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      // 1. ContrastRule: text color too close to its background.
                      Container(
                        color: Colors.white,
                        padding: const EdgeInsets.all(16),
                        child: Text(
                          _fixed ? 'readable text' : 'low contrast text',
                          style: TextStyle(
                            color: _fixed
                                ? Colors.black87
                                : const Color(0xFFDDDDDD),
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      // 2. TapTargetSizeRule (too small) + SemanticLabelRule
                      // (no Semantics wrapper, so also no label) in "before".
                      _fixed
                          ? _labeledTapTarget('tap target', size: 48)
                          : GestureDetector(
                              onTap: () {},
                              child: const SizedBox(
                                width: 20,
                                height: 20,
                                child: ColoredBox(color: Colors.red),
                              ),
                            ),
                      const SizedBox(height: 16),
                      // 3. FocusOrderRule: built (and thus traversed)
                      // right-then-left in "before", but always laid out
                      // left-then-right — the mismatch is what gets flagged.
                      SizedBox(
                        width: 116,
                        height: 48,
                        child: Stack(
                          children: _fixed
                              ? [
                                  const Positioned(
                                    left: 0,
                                    child: _NamedTapTarget('A (built first)'),
                                  ),
                                  const Positioned(
                                    left: 68,
                                    child: _NamedTapTarget('B (built second)'),
                                  ),
                                ]
                              : [
                                  const Positioned(
                                    left: 68,
                                    child: _NamedTapTarget('B (built first)'),
                                  ),
                                  const Positioned(
                                    left: 0,
                                    child: _NamedTapTarget('A (built second)'),
                                  ),
                                ],
                        ),
                      ),
                    ],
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
                        'flutter_a11y_lens: walked ${elements.length} elements, '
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

Widget _labeledTapTarget(String label, {required double size}) {
  return Semantics(
    label: label,
    button: true,
    child: GestureDetector(
      onTap: () {},
      child: SizedBox(
        width: size,
        height: size,
        child: const ColoredBox(color: Colors.blue),
      ),
    ),
  );
}

class _NamedTapTarget extends StatelessWidget {
  const _NamedTapTarget(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => _labeledTapTarget(label, size: 48);
}
