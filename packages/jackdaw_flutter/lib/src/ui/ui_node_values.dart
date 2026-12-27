import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_flutter/src/ui/ui_node.dart';

/// Reads a node's props as text and writes back where they are bound.
extension UiNodeValues on UiNode {
  /// [prop] as text, or `null` when unset.
  String? text(String prop) => switch (value(prop)) {
    null => null,
    final value => uiText(value),
  };

  /// Writes [value] where [prop] is bound, as an input does.
  void write(String prop, Object? value) {
    if (pointer(prop) case final at?) controller.write(surface.id, at, value);
  }
}
