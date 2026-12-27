import 'package:jackdaw/src/ui/catalog/ui_catalog.dart';

const List<String> _drafts = [
  'checks',
  'accessibility',
  'metadata',
  'catalogId',
];

/// The component [item] of an A2UI message as the final v1.0 writes it.
///
/// The drafts wrote `checks` for `@checks`, and the same for
/// `accessibility`, `metadata` and `catalogId`. A bare key stays when
/// [catalog] declares a prop of that name, or when the component has both
/// forms, which the schemas then reject. The drafts also allowed a
/// TextField without a value, which now has to have one, so it gets an
/// empty text.
///
/// `@metadata` is left out, since jackdaw has no extensions, and so is
/// `@catalogId` when it names [catalog]. A component in its final form is
/// returned as it is.
Object? uiFinalComponent(Object? item, UiCatalog catalog) {
  if (item is! Map<String, Object?>) return item;
  final type = item['component'];
  final props = type is String ? catalog.component(type)?.props : null;
  final bare = [
    for (final key in _drafts)
      if (item.containsKey(key) &&
          !item.containsKey('@$key') &&
          !(props?.properties.containsKey(key) ?? false))
        key,
  ];
  final noValue =
      type == 'TextField' &&
      !item.containsKey('value') &&
      (props?.required.contains('value') ?? false);
  final same =
      bare.isEmpty &&
      !noValue &&
      !item.containsKey('@metadata') &&
      item['@catalogId'] != catalog.id;
  if (same) return item;
  final last = {
    for (final MapEntry(:key, :value) in item.entries)
      bare.contains(key) ? '@$key' : key: value,
    if (noValue) 'value': '',
  }..remove('@metadata');
  if (last['@catalogId'] == catalog.id) last.remove('@catalogId');
  return last;
}
