import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_dom/src/ui_dom_node.dart';
import 'package:jackdaw_dom/src/ui_dom_node_values.dart';
import 'package:jackdaw_dom/src/ui_dom_part.dart';
import 'package:web/web.dart' as web;

const Set<String> _plain = {'DIV', 'P', 'SPAN'};

/// [part] with the `@accessibility` attributes of [node] on its element:
/// the label, whether changes are announced and whether it is hidden from
/// screen readers. Its update brings them up to date too.
UiDomPart uiDomDescribed(UiDomNode node, UiDomPart part) {
  final attributes = node.component.props['@accessibility'];
  if (attributes is! Map<String, Object?>) return part;
  final (:element, update: draw) = part;
  if (attributes['live'] case final String live) {
    element.setAttribute('aria-live', live);
  }
  final named = _named(element);
  void describe() {
    element.removeAttribute('aria-hidden');
    if (uiTruth(node.read(attributes['hidden']))) {
      element.setAttribute('aria-hidden', 'true');
    }
    final label = node.read(attributes['label']);
    if (label == null) return;
    named.setAttribute('aria-label', uiText(label));
    if (_plain.contains(named.tagName) && !named.hasAttribute('role')) {
      named.setAttribute('role', 'group');
    }
  }

  describe();
  if (draw == null) return part;
  return (
    element: element,
    update: () {
      draw();
      describe();
    },
  );
}

/// The element a screen reader stops at: the control inside a `label`, or
/// [element] itself.
web.Element _named(web.HTMLElement element) => element.tagName == 'LABEL'
    ? element.querySelector('input, textarea, select') ?? element
    : element;
