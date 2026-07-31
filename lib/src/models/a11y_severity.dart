/// How serious an [A11yViolation] is.
enum A11ySeverity {
  /// A confirmed accessibility failure (e.g. contrast ratio below WCAG AA).
  error,

  /// A likely issue that may need human judgement to confirm.
  warning,

  /// Informational — worth surfacing but not a violation on its own.
  info,
}
