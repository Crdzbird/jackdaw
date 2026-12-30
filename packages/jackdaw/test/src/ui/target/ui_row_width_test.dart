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
  test('parts of nested rows, columns and tabs count', () {
    String fitted(List<Map<String, Object?>> parts) =>
        _lowered(parts).first['component']! as String;
    List<Map<String, Object?>> screen(String leaf) => [
      {
        'id': 'root',
        'component': 'Row',
        'children': ['card', 'tabs', 'missing'],
      },
      {'id': 'card', 'component': 'Card', 'child': 'inner'},
      {
        'id': 'inner',
        'component': 'Row',
        'children': ['a', 'line', 'b'],
      },
      {'id': 'line', 'component': 'Divider'},
      {
        'id': 'tabs',
        'component': 'Tabs',
        'tabs': [
          {'title': 'One', 'child': 'a'},
        ],
      },
      {'id': 'a', 'component': 'Text', 'text': 'a'},
      {'id': 'b', 'component': leaf, 'text': 'b', 'label': 'b', 'value': false},
    ];
    expect(fitted(screen('Text')), 'Row');
    expect(fitted(screen('CheckBox')), 'Column');
  });

  test('a row that halves the half of another is too narrow', () {
    final lowered = _lowered([
      {
        'id': 'root',
        'component': 'Row',
        'children': ['text', 'half'],
      },
      {'id': 'text', 'component': 'Text', 'text': 'x'},
      {
        'id': 'half',
        'component': 'Row',
        'children': ['box', 'text'],
      },
      {'id': 'box', 'component': 'CheckBox', 'label': 'x', 'value': false},
    ]);
    expect(lowered.first['component'], 'Column');
    expect(lowered[2]['component'], 'Row');
  });

  test('a long row of texts is stacked and a loop ends', () {
    final many = [for (var i = 0; i < 7; i++) 't$i'];
    final lowered = _lowered([
      {'id': 'root', 'component': 'Row', 'children': many},
      for (final id in many) {'id': id, 'component': 'Text', 'text': id},
      {
        'id': 'loop',
        'component': 'Row',
        'children': ['loop'],
      },
    ]);
    expect(lowered.first['component'], 'Column');
    expect(lowered.last['component'], 'Row');
  });
}
