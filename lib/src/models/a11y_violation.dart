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

  /// The widget type the violation was found on, if known — as a string
  /// (`widget.runtimeType.toString()`), not a [Type], so a violation loaded
  /// from a JSON report (e.g. a CI baseline) compares equal to a freshly
  /// captured one.
  final String? widgetType;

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
    'widgetType': widgetType,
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

  factory A11yViolation.fromJson(Map<String, Object?> json) {
    final boundsJson = json['bounds'] as Map<String, Object?>?;
    return A11yViolation(
      ruleId: json['ruleId']! as String,
      message: json['message']! as String,
      severity: A11ySeverity.values.byName(json['severity']! as String),
      widgetType: json['widgetType'] as String?,
      bounds: boundsJson == null
          ? null
          : Rect.fromLTWH(
              (boundsJson['left']! as num).toDouble(),
              (boundsJson['top']! as num).toDouble(),
              (boundsJson['width']! as num).toDouble(),
              (boundsJson['height']! as num).toDouble(),
            ),
      suggestedFix: json['suggestedFix'] as String?,
    );
  }

  @override
  String toString() => 'A11yViolation($ruleId, $severity, $message)';

  // Value equality, not identity: successive tree walks produce fresh
  // instances for the same underlying issue, and callers (e.g. the overlay,
  // tracking which violation is selected; a report, diffing two walks) need
  // to recognize "the same violation" across walks rather than treat every
  // instance as new.
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is A11yViolation &&
          other.ruleId == ruleId &&
          other.message == message &&
          other.severity == severity &&
          other.widgetType == widgetType &&
          other.bounds == bounds &&
          other.suggestedFix == suggestedFix);

  @override
  int get hashCode =>
      Object.hash(ruleId, message, severity, widgetType, bounds, suggestedFix);
}
