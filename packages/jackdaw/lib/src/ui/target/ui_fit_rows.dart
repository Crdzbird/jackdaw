import 'package:jackdaw/src/ui/target/ui_row_width.dart';

const Set<String> _natural = {'Divider', 'Icon'};

/// [components] with rows that genui can lay out.
///
/// Each child of a Row that has no weight and may be wider than the row
/// leaves it gets a weight of 1: a v1.0 row shares its width between such
/// children, but genui lets them ask for infinite width and fails. A Row
/// does not stretch its children, which genui turns into infinite height
/// wherever the screen scrolls.
///
/// Rows in genui do not wrap, so a row too full for a phone is stacked: one
/// that leaves a part less than a third of its width when it holds a
/// control, or less than a sixth when it does not. Rows inside the row
/// divide their share further.
List<Map<String, Object?>> uiFitRows(List<Map<String, Object?>> components) {
  final widths = uiRowWidths(components);
  final rows = [
    for (final component in components)
      _row(component, widths[component['id']]),
  ];
  final inRows = {
    for (final component in rows)
      if (component case {
        'component': 'Row',
        'children': final List<Object?> children,
      })
        ...children,
  };
  return [
    for (final component in rows)
      {
        ...component,
        if (inRows.contains(component['id']) &&
            !component.containsKey('weight') &&
            !_natural.contains(component['component']))
          'weight': 1,
      },
  ];
}

Map<String, Object?> _row(Map<String, Object?> component, UiRowWidth? width) {
  if (component['component'] != 'Row') return component;
  final crowded = width != null && width.parts > (width.control ? 3 : 6);
  return {
    for (final MapEntry(:key, :value) in component.entries)
      if (key != 'align' || value != 'stretch') key: value,
    if (crowded) 'component': 'Column',
  };
}
