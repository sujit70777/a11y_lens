import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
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
              child: ElevatedButton(
                onPressed: () {
                  const walker = ElementTreeWalker();
                  final elements = walker.walk(context);
                  debugPrint(
                    'a11y_lens: walked ${elements.length} elements',
                  );
                },
                child: const Text('Walk the tree'),
              ),
            );
          },
        ),
      ),
    );
  }
}
