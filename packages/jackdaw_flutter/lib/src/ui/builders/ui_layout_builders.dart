import 'package:jackdaw_flutter/src/material/material.dart';
import 'package:jackdaw_flutter/src/ui/builders/ui_alignment.dart';
import 'package:jackdaw_flutter/src/ui/ui_node.dart';

/// A Column component: children one above the other, stretched across
/// unless told otherwise or the width is unbounded.
Widget uiColumnWidget(UiNode node) => _column(node, 'justify');

/// A List component: a column, or a row that scrolls sideways.
Widget uiListWidget(UiNode node) {
  if (node.component.props['direction'] != 'horizontal') {
    return _column(node, null);
  }
  return SingleChildScrollView(
    scrollDirection: Axis.horizontal,
    child: Row(
      children: [for (final child in node.nodes('children')) child.build()],
    ),
  );
}

Widget _column(UiNode node, String? justify) {
  final align = node.component.props['align'] ?? 'stretch';
  return Column(
    mainAxisSize: MainAxisSize.min,
    mainAxisAlignment: uiJustify(
      justify == null ? null : node.component.props[justify],
    ),
    crossAxisAlignment: uiAlign(align, stretchable: false),
    children: [
      for (final child in node.nodes('children'))
        if (align == 'stretch') child.build(stretch: true),
      if (align != 'stretch')
        for (final child in node.nodes('children')) child.build(),
    ],
  );
}
