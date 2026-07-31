import 'dart:math' as math;
import 'dart:ui' show Color;

/// WCAG 2.x color math: relative luminance and contrast ratio.
///
/// See https://www.w3.org/TR/WCAG21/#dfn-relative-luminance and
/// https://www.w3.org/TR/WCAG21/#dfn-contrast-ratio.
abstract final class ColorContrast {
  /// WCAG AA minimum contrast ratio for normal-size text.
  static const double aaNormalText = 4.5;

  /// WCAG AA minimum contrast ratio for large-scale text (>=18pt, or
  /// >=14pt bold).
  static const double aaLargeText = 3.0;

  /// WCAG AAA minimum contrast ratio for normal-size text.
  static const double aaaNormalText = 7.0;

  /// WCAG AAA minimum contrast ratio for large-scale text.
  static const double aaaLargeText = 4.5;

  /// The relative luminance of [color], in the range `[0, 1]`.
  ///
  /// [color]'s alpha is ignored — composite it over its background first
  /// with [compositeOver] if it isn't already opaque.
  static double relativeLuminance(Color color) {
    double linearize(double channel) {
      return channel <= 0.03928
          ? channel / 12.92
          : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
    }

    final r = linearize(color.r);
    final g = linearize(color.g);
    final b = linearize(color.b);
    return 0.2126 * r + 0.7152 * g + 0.0722 * b;
  }

  /// The WCAG contrast ratio between [a] and [b], in the range `[1, 21]`.
  /// Order of arguments does not matter.
  static double contrastRatio(Color a, Color b) {
    final luminanceA = relativeLuminance(a);
    final luminanceB = relativeLuminance(b);
    final lighter = math.max(luminanceA, luminanceB);
    final darker = math.min(luminanceA, luminanceB);
    return (lighter + 0.05) / (darker + 0.05);
  }

  /// Alpha-composites [foreground] over an opaque [background], returning
  /// the resulting opaque color. Returns [foreground] unchanged if it is
  /// already opaque.
  static Color compositeOver(Color foreground, Color background) {
    final alpha = foreground.a;
    if (alpha >= 1.0) return foreground;
    final inverse = 1.0 - alpha;
    return Color.from(
      alpha: 1.0,
      red: foreground.r * alpha + background.r * inverse,
      green: foreground.g * alpha + background.g * inverse,
      blue: foreground.b * alpha + background.b * inverse,
    );
  }
}
