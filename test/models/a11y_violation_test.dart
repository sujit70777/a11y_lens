import 'package:a11y_lens/a11y_lens.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const base = A11yViolation(
    ruleId: 'contrast',
    message: 'too low',
    severity: A11ySeverity.error,
    widgetType: String,
    suggestedFix: 'darken it',
  );

  test('violations with identical fields are equal', () {
    const other = A11yViolation(
      ruleId: 'contrast',
      message: 'too low',
      severity: A11ySeverity.error,
      widgetType: String,
      suggestedFix: 'darken it',
    );

    expect(base, other);
    expect(base.hashCode, other.hashCode);
  });

  test('violations differing in any single field are not equal', () {
    expect(base, isNot(base.copyWith(message: 'different')));
    expect(base, isNot(base.copyWith(severity: A11ySeverity.warning)));
    expect(base, isNot(base.copyWith(ruleId: 'tap-target-size')));
  });
}

extension on A11yViolation {
  A11yViolation copyWith({String? message, A11ySeverity? severity, String? ruleId}) {
    return A11yViolation(
      ruleId: ruleId ?? this.ruleId,
      message: message ?? this.message,
      severity: severity ?? this.severity,
      widgetType: widgetType,
      bounds: bounds,
      suggestedFix: suggestedFix,
    );
  }
}
