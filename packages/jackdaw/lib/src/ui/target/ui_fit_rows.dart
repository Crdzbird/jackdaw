const Set<String> _natural = {'Divider', 'Icon'};

const Set<String> _inputs = {
  'CheckBox',
  'ChoicePicker',
  'DateTimeInput',
  'Slider',
  'TextField',
};

/// [components] with rows that genui can lay out.
///
/// Each child of a Row that has no weight and may be wider than the row
/// leaves it gets a weight of 1: a v1.0 row shares its width between such
/// children, but genui lets them ask for infinite width and fails. A Row
/// does not stretch its children, which genui turns into infinite height
/// wherever the screen scrolls. More than three inputs do not fit next to
/// each other on a phone, and genui rows do not wrap, so they are stacked.
List<Map<String, Object?>> uiFitRows(List<Map<String, Object?>> components) {
  final inputs = {
    for (final component in components)
      if (_inputs.contains(component['component'])) component['id'],
  };
  final rows = [for (final component in components) _row(component, inputs)];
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

Map<String, Object?> _row(Map<String, Object?> component, Set<Object?> inputs) {
  if (component['component'] != 'Row') return component;
  final children = component['children'];
  final crowded =
      children is List<Object?> && children.where(inputs.contains).length > 3;
  return {
    for (final MapEntry(:key, :value) in component.entries)
      if (key != 'align' || value != 'stretch') key: value,
    if (crowded) 'component': 'Column',
  };
}
