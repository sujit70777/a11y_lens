import 'dart:ui';

import 'package:flutter_a11y_lens/a11y_lens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('relativeLuminance', () {
    test('white is 1.0', () {
      expect(ColorContrast.relativeLuminance(const Color(0xFFFFFFFF)), 1.0);
    });

    test('black is 0.0', () {
      expect(ColorContrast.relativeLuminance(const Color(0xFF000000)), 0.0);
    });
  });

  group('contrastRatio', () {
    test('black on white is 21:1', () {
      final ratio = ColorContrast.contrastRatio(
        const Color(0xFF000000),
        const Color(0xFFFFFFFF),
      );
      expect(ratio, closeTo(21.0, 0.01));
    });

    test('a color against itself is 1:1', () {
      const gray = Color(0xFF808080);
      expect(ColorContrast.contrastRatio(gray, gray), closeTo(1.0, 0.001));
    });

    test('is symmetric regardless of argument order', () {
      const a = Color(0xFF224488);
      const b = Color(0xFFEEDDCC);
      expect(
        ColorContrast.contrastRatio(a, b),
        ColorContrast.contrastRatio(b, a),
      );
    });

    test('mid-gray on white is below WCAG AA for normal text', () {
      final ratio = ColorContrast.contrastRatio(
        const Color(0xFF959595),
        const Color(0xFFFFFFFF),
      );
      expect(ratio, lessThan(ColorContrast.aaNormalText));
    });
  });

  group('compositeOver', () {
    test('returns an opaque color unchanged', () {
      const opaque = Color(0xFF123456);
      expect(
        ColorContrast.compositeOver(opaque, const Color(0xFFFFFFFF)),
        opaque,
      );
    });

    test('50% black over white composites to mid-gray', () {
      final result = ColorContrast.compositeOver(
        const Color(0x80000000),
        const Color(0xFFFFFFFF),
      );
      expect(result.a, 1.0);
      expect(result.r, closeTo(0.5, 0.01));
      expect(result.g, closeTo(0.5, 0.01));
      expect(result.b, closeTo(0.5, 0.01));
    });
  });
}
