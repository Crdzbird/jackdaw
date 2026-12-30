import 'package:jackdaw/src/ui/catalog/ui_catalog.dart';

const String _data = 'inputs';

/// The body of a `createSurface` with [components] and [dataModel], where
/// each input that was given a plain value reads it from the data model
/// under `/inputs`.
///
/// Models often write `"value": 5` on a slider. As a literal it could
/// never change, so the slider would not move when dragged.
Map<String, Object?> uiBindInputs(
  List<Map<String, Object?>> components,
  Object? dataModel,
  UiCatalog catalog,
) {
  final values = <String, Object?>{};
  final bound = [
    for (final component in components)
      {
        ...component,
        if (_isInput(component, catalog))
          'value': {'@path': '/$_data/${component['id']}'},
      },
  ];
  for (final component in components) {
    if (_isInput(component, catalog)) {
      values['${component['id']}'] = component['value'];
    }
  }
  final data = dataModel is Map<String, Object?> ? dataModel : null;
  return {
    'components': bound,
    if (data != null || values.isNotEmpty)
      'dataModel': {...?data, if (values.isNotEmpty) _data: values},
  };
}

bool _isInput(Map<String, Object?> component, UiCatalog catalog) {
  final props = catalog.component('${component['component']}')?.props;
  final value = component['value'];
  return props != null &&
      props.properties.containsKey('value') &&
      props.properties.containsKey('@checks') &&
      value != null &&
      value is! Map;
}
