import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_dom/src/ui_dom_node.dart';

/// Reads a node's props as text, writes back where they are bound and runs
/// its action.
extension UiDomNodeValues on UiDomNode {
  /// [prop] as text, or an empty string when unset.
  String text(String prop) => switch (value(prop)) {
    null => '',
    final value => uiText(value),
  };

  /// Writes [value] where [prop] is bound, as an input does.
  void write(String prop, Object? value) {
    if (pointer(prop) case final at?) controller.write(surface.id, at, value);
  }

  /// Runs this component's action, after a press.
  void trigger() => controller.trigger(surface.id, component, scope);
}
