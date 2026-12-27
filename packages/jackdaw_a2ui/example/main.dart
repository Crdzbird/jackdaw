import 'dart:io';

import 'package:a2ui_core/a2ui_core.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_a2ui/jackdaw_a2ui.dart';

/// The arguments a model sends when it builds a small form.
const Map<String, Object?> form = {
  'surfaceId': 'sign-up',
  'root': {
    'component': 'Column',
    'children': [
      {'component': 'Text', 'text': 'Join the club'},
      {
        'component': 'TextField',
        'label': 'Name',
        'value': {'@path': '/name'},
      },
    ],
  },
  'dataModel': {'name': 'Ana'},
};

/// Applies the UI of an agent to an a2ui_core processor, which any renderer
/// built on a2ui_core can draw. Runs without a model: in an app the tool
/// goes to `Agent(tools: [uiTool(target)])` and the model calls it.
Future<void> main() async {
  final processor = MessageProcessor(catalogs: [BasicCatalog.v1_0()]);
  final target = A2uiCoreTarget(basicCatalog, processor);
  final result = await uiTool(target).invoke(
    const ToolCallPart(id: 'call-1', name: 'render_ui', arguments: form),
  );
  final surface = processor.model.getSurface('sign-up')!;
  stdout.writeln('rejected: ${result.isError}');
  for (final component in surface.componentsModel.all) {
    stdout.writeln('${component.id}: ${component.type}');
  }
  stdout.writeln('name: ${surface.dataModel.get('/name')}');
}
