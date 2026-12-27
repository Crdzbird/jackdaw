import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw/src/ui/surface/ui_final_message.dart';
import 'package:test/test.dart';

import '../ui_fixtures.dart';

Map<String, Object?> create(
  List<Map<String, Object?>> components, {
  String version = '1.0',
  Map<String, Object?> more = const {},
}) => {
  'version': version,
  'createSurface': {'surfaceId': 's', ...more, 'components': components},
};

UiComponent root(UiSurfaces ui) => ui.surfaces['s']!.root!;

void main() {
  const check = {
    'condition': {'@path': '/ok'},
  };

  test('a message of the v1.0 drafts is read as the final one', () {
    final ui = UiSurfaces(basicCatalog);
    final draft = create([
      {
        'id': 'root',
        'component': 'TextField',
        'label': 'Name',
        'checks': [check],
        'accessibility': {'label': 'Your name'},
      },
    ], version: 'v1.0');
    expect(ui.apply(draft), isEmpty);
    expect(root(ui).props, {
      'label': 'Name',
      '@checks': [check],
      '@accessibility': {'label': 'Your name'},
      'value': '',
    });
  });

  test('extensions and the name of the own catalog are left out', () {
    final ui = UiSurfaces(basicCatalog);
    final message = create(
      [
        {
          'id': 'root',
          'component': 'Divider',
          '@metadata': {'extensions': <String, Object?>{}},
          '@catalogId': basicCatalog.id,
        },
      ],
      more: {'metadata': <String, Object?>{}},
    );
    expect(ui.apply(message), isEmpty);
    expect(root(ui).props, isEmpty);
  });

  test('both forms of a key and other catalogs are rejected', () {
    for (final extra in [
      {
        '@checks': [check],
        'checks': [check],
      },
      {'@catalogId': 'https://example.com/other.json'},
    ]) {
      final message = create([
        {'id': 'root', 'component': 'CheckBox', 'label': 'A', 'value': true}
          ..addAll(extra),
      ]);
      expect(UiSurfaces(basicCatalog).apply(message), isNotEmpty);
    }
  });

  test('a prop the catalog declares keeps its bare name', () {
    const table = UiCatalog(
      id: 'table',
      components: [
        UiComponentDefinition(
          name: 'Table',
          description: 'A table.',
          props: ObjectSchema(properties: {'metadata': Schema.string()}),
        ),
      ],
    );
    final ui = UiSurfaces(table);
    final message = create([
      {'id': 'root', 'component': 'Table', 'metadata': 'page 1'},
    ]);
    expect(ui.apply(message), isEmpty);
    expect(root(ui).props, {'metadata': 'page 1'});
  });

  test('a message in its final form is not copied', () {
    expect(uiFinalMessage(formSurface, basicCatalog), same(formSurface));
    expect(uiFinalMessage('text', basicCatalog), 'text');
    expect(uiFinalMessage(const {'version': 1}, basicCatalog), {'version': 1});
  });
}
