import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../core/element_tree_walker.dart';
import '../models/a11y_severity.dart';
import '../models/a11y_violation.dart';
import '../rules/a11y_rule.dart';
import '../rules/contrast_rule.dart';
import '../rules/tap_target_size_rule.dart';

/// Wrap the root of an app in [A11yLensOverlay] to audit it live:
///
/// ```dart
/// void main() {
///   runApp(A11yLensOverlay(child: const MyApp()));
/// }
/// ```
///
/// After every frame, it walks the widget tree below [child], runs [rules]
/// against the snapshot, and draws a colored outline over each violating
/// widget — red for [A11ySeverity.error], amber for
/// [A11ySeverity.warning], blue for [A11ySeverity.info]. Tapping an outline
/// opens a popover with the rule, message, and suggested fix.
///
/// A no-op in release builds: [build] returns [child] unchanged, so the
/// walker, rules, and overlay widgets are all compiled away since
/// `kReleaseMode` is a compile-time constant. Set [enabled] to false to
/// also disable it in debug/profile builds (e.g. behind a feature flag).
class A11yLensOverlay extends StatefulWidget {
  const A11yLensOverlay({
    super.key,
    required this.child,
    this.rules = const [ContrastRule(), TapTargetSizeRule()],
    this.enabled = true,
  });

  final Widget child;

  /// The checks run against every walked frame. Defaults to the built-in
  /// contrast and tap-target-size rules; pass a custom list to add
  /// team-specific rules or drop the defaults.
  final List<A11yRule> rules;

  /// Set to false to disable auditing without removing the widget (e.g.
  /// from a debug settings toggle). Has no effect in release builds, which
  /// are always disabled.
  final bool enabled;

  @override
  State<A11yLensOverlay> createState() => _A11yLensOverlayState();
}

class _A11yLensOverlayState extends State<A11yLensOverlay> {
  static const ElementTreeWalker _walker = ElementTreeWalker();

  final GlobalKey _childKey = GlobalKey(debugLabel: 'a11yLensChild');

  List<A11yViolation> _violations = const [];
  A11yViolation? _selected;

  bool get _active => widget.enabled && !kReleaseMode;

  @override
  void initState() {
    super.initState();
    if (_active) _scheduleWalk();
  }

  @override
  void didUpdateWidget(covariant A11yLensOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_active) {
      _scheduleWalk();
    } else if (_violations.isNotEmpty || _selected != null) {
      setState(() {
        _violations = const [];
        _selected = null;
      });
    }
  }

  void _scheduleWalk() {
    WidgetsBinding.instance.addPostFrameCallback((_) => _walk());
  }

  void _walk() {
    if (!mounted || !_active) return;

    final context = _childKey.currentContext;
    if (context == null) {
      _scheduleWalk();
      return;
    }

    final elements = _walker.walk(context);
    final violations = <A11yViolation>[
      for (final rule in widget.rules) ...rule.check(elements),
    ];

    setState(() {
      _violations = violations;
      if (_selected != null && !violations.contains(_selected)) {
        _selected = null;
      }
    });

    // Re-walking on every post-frame callback (rather than once) is what
    // makes this "live": it stays in sync as the app's own state changes
    // (animations, navigation, async data) with no extra calls from the
    // host app. addPostFrameCallback only fires after a frame that already
    // happened for some other reason, so an idle app costs nothing.
    _scheduleWalk();
  }

  @override
  Widget build(BuildContext context) {
    if (!_active) return widget.child;

    // A11yLensOverlay wraps the app from outside, so this subtree sits
    // above the app's own Directionality (usually established by
    // MaterialApp/CupertinoApp) — the outline/popover widgets need their
    // own ambient one rather than relying on the child's.
    return Directionality(
      textDirection: TextDirection.ltr,
      child: Stack(
        children: [
          KeyedSubtree(key: _childKey, child: widget.child),
          for (final violation in _violations)
            if (violation.bounds != null)
              _ViolationOutline(
                violation: violation,
                selected: violation == _selected,
                onTap: () => setState(() => _selected = violation),
              ),
          if (_selected != null)
            _ViolationDetailPopover(
              violation: _selected!,
              onDismiss: () => setState(() => _selected = null),
            ),
        ],
      ),
    );
  }
}

Color _colorForSeverity(A11ySeverity severity) {
  switch (severity) {
    case A11ySeverity.error:
      return const Color(0xFFE53935);
    case A11ySeverity.warning:
      return const Color(0xFFFFB300);
    case A11ySeverity.info:
      return const Color(0xFF1E88E5);
  }
}

IconData _iconForSeverity(A11ySeverity severity) {
  switch (severity) {
    case A11ySeverity.error:
      return Icons.error;
    case A11ySeverity.warning:
      return Icons.warning;
    case A11ySeverity.info:
      return Icons.info;
  }
}

class _ViolationOutline extends StatelessWidget {
  const _ViolationOutline({
    required this.violation,
    required this.selected,
    required this.onTap,
  });

  final A11yViolation violation;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Positioned.fromRect(
      rect: violation.bounds!,
      child: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onTap: onTap,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(
              color: _colorForSeverity(violation.severity),
              width: selected ? 3 : 2,
            ),
          ),
        ),
      ),
    );
  }
}

class _ViolationDetailPopover extends StatelessWidget {
  const _ViolationDetailPopover({
    required this.violation,
    required this.onDismiss,
  });

  final A11yViolation violation;
  final VoidCallback onDismiss;

  static const double _width = 280.0;
  static const double _estimatedHeight = 180.0;
  static const double _margin = 8.0;

  @override
  Widget build(BuildContext context) {
    final screenSize = MediaQuery.sizeOf(context);
    final bounds = violation.bounds;
    final color = _colorForSeverity(violation.severity);

    final left = (bounds?.left ?? (screenSize.width - _width) / 2)
        .clamp(_margin, math.max(_margin, screenSize.width - _width - _margin))
        .toDouble();

    var top = (bounds?.bottom ?? screenSize.height / 2) + _margin;
    if (top + _estimatedHeight > screenSize.height - _margin) {
      top = (bounds?.top ?? screenSize.height / 2) - _estimatedHeight - _margin;
    }
    top = top
        .clamp(
          _margin,
          math.max(_margin, screenSize.height - _estimatedHeight - _margin),
        )
        .toDouble();

    return Stack(
      children: [
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onDismiss,
            child: const ColoredBox(color: Colors.transparent),
          ),
        ),
        Positioned(
          left: left,
          top: top,
          width: _width,
          child: Material(
            elevation: 8,
            borderRadius: BorderRadius.circular(8),
            color: const Color(0xFF212121),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      Icon(_iconForSeverity(violation.severity), color: color, size: 18),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          violation.ruleId,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      GestureDetector(
                        onTap: onDismiss,
                        child: const Icon(
                          Icons.close,
                          color: Colors.white70,
                          size: 18,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    violation.message,
                    style: const TextStyle(color: Colors.white),
                  ),
                  if (violation.suggestedFix != null) ...[
                    const SizedBox(height: 8),
                    Text(
                      violation.suggestedFix!,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
