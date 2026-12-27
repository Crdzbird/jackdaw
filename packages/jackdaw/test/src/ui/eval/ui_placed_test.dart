import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

final class _Node with UiPlaced {
  new(this.surface, String id, {this.ancestors = const []})
    : component = surface.components[id]!;

  @override
  final UiSurface surface;

  @override
  final UiComponent component;

  @override
  final List<String> ancestors;

  @override
  UiScope get scope => UiScope(surface.data);

  @override
  UiEvaluator get evaluator => UiEvaluator(basicCatalog);
}

void main() {
  final ui = UiSurfaces(basicCatalog)
    ..applyAll([
      {
        'version': '1.0',
        'createSurface': {
          'surfaceId': 's',
          'components': [
            {
              'id': 'root',
              'component': 'Column',
              'children': ['level', 'birds', 'gone'],
            },
            {
              'id': 'level',
              'component': 'Slider',
              'max': 10,
              'value': {'@path': '/level'},
              '@checks': [
                {
                  'condition': {'@path': '/ok'},
                  'message': 'Too loud.',
                },
              ],
            },
            {
              'id': 'birds',
              'component': 'List',
              'children': {'componentId': 'bird', 'path': '/birds'},
            },
            {'id': 'bird', 'component': 'Text', 'text': 'A bird'},
          ],
          'dataModel': {
            'level': '4.5',
            'ok': false,
            'birds': ['jackdaw', 'rook'],
          },
        },
      },
    ]);
  final surface = ui.surfaces['s']!;

  test('props are read where the component is', () {
    final level = _Node(surface, 'level');
    expect(level.value('value'), '4.5');
    expect(level.number('value'), 4.5);
    expect(level.number('max'), 10);
    expect(level.number('label'), isNull);
    expect(level.pointer('value'), '/level');
    expect(level.pointer('max'), isNull);
    expect(level.truth('value'), isFalse);
    expect(level.checkMessages, ['Too loud.']);
    expect(level.read({'@call': 'nothing'}), isNull);
  });

  test('children skip what is missing and repeat a template', () {
    final root = _Node(surface, 'root').childrenOf('children');
    expect(root.map((c) => c.$1.id), ['level', 'birds']);
    final birds = _Node(surface, 'birds').childrenOf('children');
    expect(birds.map((c) => c.$1.id), ['bird', 'bird']);
    expect(birds.map((c) => c.$2.read('')), ['jackdaw', 'rook']);
    expect(_Node(surface, 'bird').childrenOf('children'), isEmpty);
  });

  test('a component is never its own child', () {
    final below = _Node(surface, 'birds', ancestors: ['root', 'bird']);
    expect(below.childOf('bird'), isNull);
    expect(below.childrenOf('children'), isEmpty);
    final deep = _Node(surface, 'birds', ancestors: List.filled(33, 'x'));
    expect(deep.childOf('bird'), isNull);
  });
}
