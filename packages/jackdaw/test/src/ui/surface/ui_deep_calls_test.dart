import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

Map<String, Object?> screen(Object? condition, {Object? child = 'text'}) => {
  'version': '1.0',
  'createSurface': {
    'surfaceId': 's',
    'components': [
      {
        'id': 'root',
        'component': 'Button',
        'child': child,
        '@checks': [
          {'condition': condition},
        ],
        'action': {
          'event': {'name': 'send'},
        },
      },
      {'id': 'text', 'component': 'Text', 'text': 'Send'},
    ],
  },
};

Object? nested(int depth) => depth == 0
    ? {'@path': '/ok'}
    : {
        '@call': 'not',
        'args': {'value': nested(depth - 1)},
      };

void main() {
  test('messages may nest calls deeper than a model is allowed to', () {
    expect(UiSurfaces(basicCatalog).apply(screen(nested(4))), isEmpty);
    expect(UiSurfaces(basicCatalog).apply(screen(nested(9))), isNotEmpty);
    expect(
      basicCatalog.schemas.messages.validate([screen(nested(4))]),
      isNotEmpty,
    );
  });

  test('a problem names the field that is wrong, not another message', () {
    final ui = UiSurfaces(basicCatalog)..apply(screen(nested(1)));
    final update = {
      'version': '1.0',
      'updateComponents':
          (screen(nested(1), child: 3)['createSurface']! as Map),
    };
    final problem = ui.apply(update).single;
    expect(problem.path, '/updateComponents/components/0/child');
  });
}
