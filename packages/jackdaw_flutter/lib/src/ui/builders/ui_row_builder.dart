import 'package:jackdaw_flutter/src/material/material.dart';
import 'package:jackdaw_flutter/src/ui/builders/ui_alignment.dart';
import 'package:jackdaw_flutter/src/ui/ui_node.dart';

const Map<String, double> _leastWidths = {
  'Card': 104,
  'Column': 104,
  'List': 104,
  'CheckBox': 160,
  'ChoicePicker': 160,
  'DateTimeInput': 160,
  'Slider': 160,
  'TextField': 160,
};

int _flex(num weight) => weight.round().clamp(1, 1000);

num _lightest(Iterable<num> weights) =>
    weights.isEmpty ? 1 : weights.reduce((a, b) => a < b ? a : b);

/// A Row component: children side by side, each taking its weight of the
/// width, or as little as it needs. Weights and stretching apply only
/// where the row's size is bounded, so it never asks for infinite space.
/// A child without a weight may take as much as the lightest one with.
///
/// Without weights, buttons and children that would get too narrow to
/// read or press go on to the next line instead.
Widget uiRowWidget(UiNode node) {
  final nodes = node.nodes('children');
  final weights = <num>[for (final child in nodes) ?child.number('weight')];
  final lightest = _lightest(weights);
  return LayoutBuilder(
    builder: (context, constraints) {
      final width = constraints.maxWidth;
      if (weights.isEmpty && width.isFinite && _wraps(nodes, width)) {
        return _wrapped(node, nodes, width);
      }
      return Row(
        mainAxisAlignment: uiJustify(node.component.props['justify']),
        crossAxisAlignment: uiAlign(
          node.component.props['align'] ?? 'center',
          stretchable: constraints.hasBoundedHeight,
        ),
        children: [
          for (final child in nodes)
            if (constraints.hasBoundedWidth)
              Flexible(
                flex: _flex(child.number('weight') ?? lightest),
                fit: child.number('weight') == null
                    ? FlexFit.loose
                    : FlexFit.tight,
                child: child.build(),
              ),
          if (!constraints.hasBoundedWidth)
            for (final child in nodes) child.build(),
        ],
      );
    },
  );
}

double _least(UiNode node) => _leastWidths[node.component.type] ?? 0;

double _widest(List<UiNode> nodes) =>
    nodes.map(_least).fold(0, (a, b) => a > b ? a : b);

bool _wraps(List<UiNode> nodes, double width) =>
    nodes.length > 1 &&
    (nodes.every((node) => node.component.type == 'Button') ||
        _widest(nodes) * nodes.length > width);

Widget _wrapped(UiNode node, List<UiNode> nodes, double width) {
  final least = _widest(nodes);
  final lanes = least == 0 ? 1 : (width / least).floor().clamp(1, 12);
  return Wrap(
    alignment: uiWrapJustify(node.component.props['justify']),
    crossAxisAlignment: WrapCrossAlignment.center,
    children: [
      for (final child in nodes)
        SizedBox(
          width: _least(child) == 0 ? null : (width / lanes).floorToDouble(),
          child: child.build(),
        ),
    ],
  );
}
