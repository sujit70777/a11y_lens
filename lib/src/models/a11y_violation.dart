import 'package:flutter/widgets.dart';

import 'a11y_severity.dart';

/// A single accessibility issue found by an [A11yRule] on a live widget.
@immutable
class A11yViolation {
  const A11yViolation({
    required this.ruleId,
    required this.message,
    required this.severity,
    this.widgetType,
    this.bounds,
    this.suggestedFix,
  });

  /// Id of the [A11yRule] that raised this violation (e.g. `'contrast'`).
  final String ruleId;

  /// Human-readable description of what's wrong.
  final String message;

  final A11ySeverity severity;

  /// The widget type the violation was found on, if known.
  final Type? widgetType;

  /// Global screen bounds of the violating widget, used to draw the overlay
  /// outline. Absent if the widget has no render geometry.
  final Rect? bounds;

  /// Actionable guidance for fixing the violation, shown in the overlay's
  /// detail popover.
  final String? suggestedFix;

  Map<String, Object?> toJson() => {
    'ruleId': ruleId,
    'message': message,
    'severity': severity.name,
    'widgetType': widgetType?.toString(),
    'bounds': bounds == null
        ? null
        : {
            'left': bounds!.left,
            'top': bounds!.top,
            'width': bounds!.width,
            'height': bounds!.height,
          },
    'suggestedFix': suggestedFix,
  };

  @override
  String toString() => 'A11yViolation($ruleId, $severity, $message)';
}
