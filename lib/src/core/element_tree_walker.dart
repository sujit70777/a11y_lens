import 'package:flutter/widgets.dart';

import '../models/a11y_element_info.dart';

/// Walks the live [Element] tree below a [BuildContext] and captures a
/// snapshot of every descendant: widget type, global render bounds, and any
/// explicit [Semantics] it carries.
///
/// This is the internal API rules are built on — it does no UI work and no
/// checking itself, just a single, cheap-as-possible traversal per frame.
/// Meant to be run from a post-frame callback, after layout has completed,
/// so [RenderBox] bounds are valid.
class ElementTreeWalker {
  const ElementTreeWalker();

  /// Returns a flattened, depth-first snapshot of every element below
  /// [context]. [context] itself is not included.
  List<A11yElementInfo> walk(BuildContext context) {
    final elements = <A11yElementInfo>[];

    void visit(Element element, int depth) {
      elements.add(_capture(element, depth));
      element.visitChildren((child) => visit(child, depth + 1));
    }

    context.visitChildElements((child) => visit(child, 0));
    return elements;
  }

  A11yElementInfo _capture(Element element, int depth) {
    final widget = element.widget;

    return A11yElementInfo(
      element: element,
      widget: widget,
      widgetType: widget.runtimeType,
      depth: depth,
      bounds: _boundsOf(element),
      semanticsProperties: widget is Semantics ? widget.properties : null,
    );
  }

  Rect? _boundsOf(Element element) {
    // `Element.renderObject` walks down to the nearest descendant render
    // object, not just this element's own — most interactive widgets
    // (GestureDetector, IconButton, ElevatedButton, ...) are composed
    // widgets with no RenderObject of their own, so restricting this to
    // RenderObjectElements would leave them with no bounds at all.
    final renderObject = element.renderObject;
    if (renderObject is! RenderBox) return null;
    if (!renderObject.attached || !renderObject.hasSize) return null;

    try {
      final origin = renderObject.localToGlobal(Offset.zero);
      return origin & renderObject.size;
    } on Object {
      // localToGlobal walks up to the root render object; it can throw if
      // the tree is mid-mutation (e.g. an ancestor was just unmounted).
      return null;
    }
  }
}
