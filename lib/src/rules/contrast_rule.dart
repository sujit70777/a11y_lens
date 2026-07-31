import 'package:flutter/material.dart';

import '../models/a11y_element_info.dart';
import '../models/a11y_severity.dart';
import '../models/a11y_violation.dart';
import '../utils/color_contrast.dart';
import 'a11y_rule.dart';

/// Which WCAG conformance level [ContrastRule] enforces.
enum A11yContrastLevel {
  /// WCAG AA: 4.5:1 for normal text, 3:1 for large text.
  aa,

  /// WCAG AAA: 7:1 for normal text, 4.5:1 for large text.
  aaa,
}

/// Flags [Text] widgets whose resolved color has insufficient contrast
/// against the nearest solid background behind them.
///
/// Background is detected by walking up from the text's element to the
/// first ancestor widget that paints an opaque color — [ColoredBox],
/// [Container], [DecoratedBox] (with a [BoxDecoration] color), [Material],
/// or [Scaffold]. If none is found, the widget is skipped rather than
/// guessed at, to avoid false positives.
class ContrastRule extends A11yRule {
  /// [minimumRatio], if set, overrides the WCAG-derived threshold for every
  /// text size — the hook for teams enforcing a brand contrast minimum
  /// stricter than WCAG.
  const ContrastRule({this.level = A11yContrastLevel.aa, this.minimumRatio});

  final A11yContrastLevel level;
  final double? minimumRatio;

  @override
  String get id => 'contrast';

  @override
  String get description =>
      'Text must have sufficient contrast against its background '
      '(WCAG ${level.name.toUpperCase()}).';

  @override
  List<A11yViolation> check(List<A11yElementInfo> elements) {
    final violations = <A11yViolation>[];

    for (final info in elements) {
      final widget = info.widget;
      if (widget is! Text) continue;
      if (!info.element.mounted) continue;

      final style = _resolveStyle(info.element, widget);
      final foreground = style.color;
      if (foreground == null || foreground.a <= 0.0) continue;

      final background = _findAncestorBackground(info.element);
      if (background == null) continue;

      final resolvedForeground = ColorContrast.compositeOver(
        foreground,
        background,
      );
      final ratio = ColorContrast.contrastRatio(resolvedForeground, background);

      final isLargeText = _isLargeText(style);
      final threshold = minimumRatio ?? _thresholdFor(isLargeText);

      if (ratio >= threshold) continue;

      violations.add(
        A11yViolation(
          ruleId: id,
          severity: A11ySeverity.error,
          widgetType: info.widgetType.toString(),
          bounds: info.bounds,
          message:
              'Text contrast ratio ${ratio.toStringAsFixed(2)}:1 is below the '
              '${threshold.toStringAsFixed(1)}:1 minimum for '
              '${isLargeText ? 'large' : 'normal'} text.',
          suggestedFix:
              'Darken the text or lighten its background so the contrast '
              'ratio is at least ${threshold.toStringAsFixed(1)}:1.',
        ),
      );
    }

    return violations;
  }

  TextStyle _resolveStyle(BuildContext context, Text widget) {
    final defaultStyle = DefaultTextStyle.of(context).style;
    return widget.style == null
        ? defaultStyle
        : defaultStyle.merge(widget.style);
  }

  bool _isLargeText(TextStyle style) {
    final fontSize = style.fontSize ?? 14.0;
    final isBold = (style.fontWeight ?? FontWeight.normal).value >= 700;
    return fontSize >= 18.0 || (fontSize >= 14.0 && isBold);
  }

  double _thresholdFor(bool isLargeText) {
    switch (level) {
      case A11yContrastLevel.aa:
        return isLargeText
            ? ColorContrast.aaLargeText
            : ColorContrast.aaNormalText;
      case A11yContrastLevel.aaa:
        return isLargeText
            ? ColorContrast.aaaLargeText
            : ColorContrast.aaaNormalText;
    }
  }

  Color? _findAncestorBackground(Element element) {
    Color? found;
    element.visitAncestorElements((ancestor) {
      found = _backgroundColorOf(ancestor.widget);
      return found == null;
    });
    return found;
  }

  Color? _backgroundColorOf(Widget widget) {
    if (widget is ColoredBox) return widget.color;
    if (widget is Container) {
      if (widget.color != null) return widget.color;
      final decoration = widget.decoration;
      if (decoration is BoxDecoration) return decoration.color;
      return null;
    }
    if (widget is DecoratedBox) {
      final decoration = widget.decoration;
      if (decoration is BoxDecoration) return decoration.color;
      return null;
    }
    if (widget is Material) return widget.color;
    if (widget is Scaffold) return widget.backgroundColor;
    return null;
  }
}
