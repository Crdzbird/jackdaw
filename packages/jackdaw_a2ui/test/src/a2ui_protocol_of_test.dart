import 'package:a2ui_core/a2ui_core.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_a2ui/jackdaw_a2ui.dart';
import 'package:test/test.dart';

void main() {
  test('props new in v1.0 reach a v1.0 processor', () {
    final core = MessageProcessor<ComponentApi>(
      catalogs: [BasicCatalog.v1_0()],
    );
    final problems = A2uiCoreTarget(basicCatalog, core).show([
      {
        'version': '1.0',
        'createSurface': {
          'surfaceId': 's',
          'components': [
            {
              'id': 'root',
              'component': 'TextField',
              'label': 'Name',
              'value': {'@path': '/name'},
              'placeholder': 'Ana',
              '@checks': [
                {
                  'condition': {
                    '@call': 'required',
                    'args': {
                      'value': {'@path': '/name'},
                    },
                  },
                },
              ],
            },
          ],
        },
      },
    ]);
    expect(problems, isEmpty);
    final field = core.model.getSurface('s')!.componentsModel.all.single;
    expect(field.properties['placeholder'], 'Ana');
  });

  test('the version of the processor decides over its catalogs', () {
    final core = MessageProcessor<ComponentApi>(
      catalogs: [BasicCatalog.v1_0()],
      defaultVersion: A2uiProtocolVersion.v0_9,
    );
    expect(a2uiProtocolOf(core), UiProtocol.v0_9);
  });
}
