import 'package:a2ui_core/a2ui_core.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_a2ui/jackdaw_a2ui.dart';
import 'package:test/test.dart';

const Map<String, Object?> form = {
  'surfaceId': 's',
  'root': {
    'component': 'Column',
    'children': [
      {'component': 'Text', 'text': 'Hello'},
      {
        'component': 'TextField',
        'label': 'Name',
        'value': {'@path': '/name'},
      },
      {
        'component': 'Button',
        'child': {'component': 'Text', 'text': 'Go'},
        'action': {
          'event': {'name': 'go'},
        },
      },
    ],
  },
  'dataModel': {'name': 'Ana'},
};

MessageProcessor<ComponentApi> processor([
  Catalog<ComponentApi, FunctionImplementation>? catalog,
]) => MessageProcessor(catalogs: [catalog ?? BasicCatalog.v1_0()]);

void main() {
  for (final (protocol, catalog) in [
    (UiProtocol.v1_0, BasicCatalog.v1_0()),
    (UiProtocol.v0_9, BasicCatalog.v0_9()),
  ]) {
    test(
      'a tree from the agent reaches a ${protocol.name} processor',
      () async {
        final core = processor(catalog);
        final target = A2uiCoreTarget(basicCatalog, core);
        expect(target.protocol, protocol);
        expect(target.schemas.catalog, same(basicCatalog));
        final result = await uiTool(target).invoke(
          const ToolCallPart(id: 'c', name: 'render_ui', arguments: form),
        );
        expect(result.isError, isFalse);
        final surface = core.model.getSurface('s')!;
        expect(surface.componentsModel.all.map((c) => c.id), contains('root'));
        expect(surface.dataModel.get('/name'), 'Ana');
        expect(target.show(uiTreeMessages(form, basicCatalog)), isEmpty);
        expect(core.model.allSurfaces, hasLength(1));
      },
    );
  }

  test('what a2ui_core rejects comes back as a problem', () {
    final target = A2uiCoreTarget(
      basicCatalog,
      processor(),
      catalogId: 'unknown',
    );
    final problems = target.show(uiTreeMessages(form, basicCatalog));
    expect(problems.single.code, UiProblemCode.validationFailed);
  });

  test('actions from a2ui_core become actions for the agent', () {
    final action = uiActionFromA2ui(
      A2uiRendererAction(
        name: 'go',
        surfaceId: 's',
        sourceComponentId: 'button1',
        timestamp: DateTime.utc(2026),
        context: {'name': 'Ana'},
        userMessage: 'Send it',
      ),
    );
    expect(action.userMessage, 'Send it');
    expect(uiActionMessage(action).text, contains('"context":{"name":"Ana"}'));
  });
}
