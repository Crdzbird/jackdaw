import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

List<Map<String, Object?>> _lowered(List<Map<String, Object?>> components) {
  final messages = uiLowerToV09([
    {
      'version': '1.0',
      'updateComponents': {'surfaceId': 's', 'components': components},
    },
  ], basicCatalog);
  final body = messages.single['updateComponents']! as Map;
  return (body['components']! as List).cast();
}

void main() {
  test('children of a row that may be too wide get a weight', () {
    final lowered = _lowered([
      {
        'id': 'root',
        'component': 'Row',
        'align': 'stretch',
        'children': ['icon', 'field', 'heavy'],
      },
      {'id': 'icon', 'component': 'Icon', 'name': 'star'},
      {'id': 'field', 'component': 'TextField', 'label': 'Name'},
      {'id': 'heavy', 'component': 'Text', 'text': 'x', 'weight': 3},
      {'id': 'loose', 'component': 'Text', 'text': 'y'},
    ]);
    expect(lowered.first.containsKey('align'), isFalse);
    expect(
      [for (final component in lowered) component['weight']],
      [null, null, 1, 3, null],
    );
  });

  test('a row of more than three inputs is stacked', () {
    final lowered = _lowered([
      {
        'id': 'root',
        'component': 'Row',
        'align': 'center',
        'children': ['a', 'b', 'c', 'd'],
      },
      for (final id in ['a', 'b', 'c', 'd'])
        {'id': id, 'component': 'CheckBox', 'label': id, 'value': false},
    ]);
    expect(lowered.first['component'], 'Column');
    expect(lowered.first['align'], 'center');
    expect(lowered.last.containsKey('weight'), isFalse);
  });
}
