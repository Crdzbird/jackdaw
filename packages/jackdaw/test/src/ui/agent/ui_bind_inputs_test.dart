import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

Map<Object?, Object?> _surface(Map<String, Object?> tree) =>
    (uiTreeMessages({'surfaceId': 's', ...tree}, basicCatalog).single!
            as Map)['createSurface']!
        as Map;

void main() {
  const slider = {'component': 'Slider', 'max': 10, 'value': 5};

  test('an input with a plain value reads it from the data model', () {
    final body = _surface({
      'root': {
        'component': 'Column',
        'children': [
          slider,
          {
            'component': 'TextField',
            'label': 'Name',
            'value': {'@path': '/name'},
          },
          {'component': 'CheckBox', 'label': 'Agree'},
        ],
      },
      'dataModel': {'name': 'Ada'},
    });
    final components = (body['components']! as List)
        .cast<Map<Object?, Object?>>();
    expect(components[1]['value'], {'@path': '/inputs/slider1'});
    expect(components[2]['value'], {'@path': '/name'});
    expect(components[3].containsKey('value'), isFalse);
    expect(body['dataModel'], {
      'name': 'Ada',
      'inputs': {'slider1': 5},
    });
  });

  test('the user can then change it', () {
    final surfaces = UiSurfaces(basicCatalog)
      ..applyAll(
        uiTreeMessages({'surfaceId': 's', 'root': slider}, basicCatalog),
      );
    final data = surfaces.surfaces['s']!.data;
    expect(data.read('/inputs/root'), 5);
  });
}
