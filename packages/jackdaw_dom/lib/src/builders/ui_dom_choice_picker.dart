import 'dart:js_interop';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_dom/src/builders/ui_dom_events.dart';
import 'package:jackdaw_dom/src/builders/ui_dom_lazy_text.dart';
import 'package:jackdaw_dom/src/ui_dom_node.dart';
import 'package:jackdaw_dom/src/ui_dom_node_values.dart';
import 'package:jackdaw_dom/src/ui_dom_part.dart';
import 'package:web/web.dart' as web;

int _pickers = 0;

typedef _Option = ({
  web.HTMLLabelElement row,
  web.HTMLInputElement input,
  web.Text text,
  Object? label,
});

/// A ChoicePicker component bound to a list of chosen values: radio
/// buttons for one choice or checkboxes for several, shown as chips when
/// asked, with a filter field when the component is filterable.
UiDomPart uiDomChoicePicker(UiDomNode node) {
  final props = node.component.props;
  final exclusive = props['variant'] != 'multipleSelection';
  final legend = web.HTMLLegendElement();
  final chips = props['displayStyle'] == 'chips' ? ' jd-chips' : '';
  final box = web.HTMLFieldSetElement()
    ..className = 'jd-choices$chips'
    ..append(legend);
  final filter = web.HTMLInputElement()
    ..type = 'search'
    ..placeholder = 'Filter';
  if (props['filterable'] == true) box.append(filter);
  final options = _options(node, exclusive: exclusive);
  for (final option in options) {
    box.append(option.row);
  }
  void show() {
    final wanted = filter.value.toLowerCase();
    for (final option in options) {
      final found = option.text.data.toLowerCase().contains(wanted);
      option.row.hidden = (!found).toJS;
    }
  }

  uiDomOn(filter, 'input', show);
  void update() {
    legend.textContent = node.text('label');
    final now = _chosen(node);
    for (final option in options) {
      option.input.checked = now.contains(option.input.value);
      option.text.data = uiText(node.read(option.label));
    }
    final messages = node.checkMessages;
    uiDomLazyText(
      box,
      messages.isEmpty ? '' : messages.first,
      () => web.HTMLElement.small()..className = 'jd-error',
    );
    show();
  }

  update();
  return (element: box, update: update);
}

/// A row for each option of the picker [node], which writes the chosen
/// values when it is pressed.
List<_Option> _options(UiDomNode node, {required bool exclusive}) {
  final group = 'jd-choice-${_pickers++}';
  _Option option(String value, Object? label) {
    final input = web.HTMLInputElement()
      ..type = exclusive ? 'radio' : 'checkbox'
      ..name = group
      ..value = value;
    uiDomOn(input, 'change', () {
      final others = _chosen(node).where((v) => v != value && !exclusive);
      node.write('value', [...others, if (input.checked) value]);
    });
    final text = web.Text();
    final row = web.HTMLLabelElement()
      ..className = 'jd-choice'
      ..append(input)
      ..append(text);
    return (row: row, input: input, text: text, label: label);
  }

  return [
    if (node.component.props['options'] case final List<Object?> list)
      for (final item in list.whereType<Map<String, Object?>>())
        if (item['value'] case final String value) option(value, item['label']),
  ];
}

Set<String> _chosen(UiDomNode node) => switch (node.value('value')) {
  final List<Object?> values => {for (final v in values) uiText(v)},
  final String value => {value},
  _ => const {},
};
