const Set<String> _narrow = {'Divider', 'Icon'};

const Set<String> _controls = {
  'Button',
  'CheckBox',
  'ChoicePicker',
  'DateTimeInput',
  'Slider',
  'TextField',
};

/// How finely the rows in a component divide its width: its narrowest part
/// gets one of `parts` equal shares. Also whether it holds a control, which
/// cannot shrink the way text does.
typedef UiRowWidth = ({int parts, bool control});

/// The width of each of [components] by id, nested rows included.
///
/// Children that are not in [components] count as one part. A component
/// that contains itself counts as none where it repeats.
Map<Object?, UiRowWidth> uiRowWidths(List<Map<String, Object?>> components) {
  final byId = {for (final c in components) c['id']: c};
  final widths = <Object?, UiRowWidth>{};
  UiRowWidth width(Object? id) {
    if (widths[id] case final known?) return known;
    final component = byId[id];
    if (component == null) return (parts: 1, control: false);
    widths[id] = (parts: 0, control: false);
    return widths[id] = _width(component, [
      for (final child in _children(component)) width(child),
    ]);
  }

  byId.keys.forEach(width);
  return widths;
}

UiRowWidth _width(Map<String, Object?> component, List<UiRowWidth> children) {
  final name = component['component'];
  if (_narrow.contains(name)) return (parts: 0, control: false);
  if (_controls.contains(name)) return (parts: 1, control: true);
  var beside = 0;
  var finest = 1;
  var control = false;
  for (final child in children) {
    if (child.parts > 0) beside++;
    if (child.parts > finest) finest = child.parts;
    control = control || child.control;
  }
  return (
    parts: name == 'Row' && beside > 1 ? beside * finest : finest,
    control: control,
  );
}

Iterable<Object?> _children(Map<String, Object?> component) => [
  ?component['child'],
  if (component['children'] case final List<Object?> children) ...children,
  if (component['tabs'] case final List<Object?> tabs)
    for (final tab in tabs)
      if (tab case {'child': final Object child}) child,
];
