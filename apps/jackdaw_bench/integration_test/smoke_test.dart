import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/bench_tools.dart';
import 'package:jackdaw_flutter/jackdaw_flutter.dart';
import 'package:jackdaw_native/jackdaw_native.dart';

import 'bench_config.dart';

/// A form whose text field is bound to the data model.
const Map<String, Object?> smokeForm = {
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
    ],
  },
  'dataModel': {'name': 'Ana'},
};

/// Checks the parts that depend on the platform: the native library, the
/// widgets, and with JACKDAW_MODEL set, a model that answers and calls a
/// tool.
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('the native library loads and searches', (tester) async {
    final index = NativeVectorIndex(3);
    addTearDown(index.dispose);
    await index.add({
      'x': Float32List.fromList([1, 0, 0]),
      'y': Float32List.fromList([0, 1, 0]),
    });
    final hits = await index.search(Float32List.fromList([0.9, 0.1, 0]), k: 1);
    expect(hits.single.id, 'x');
  });

  testWidgets('a screen from the agent draws and takes input', (tester) async {
    final controller = UiSurfaceController(basicCatalog);
    addTearDown(controller.dispose);
    final result = await controller.tool().invoke(
      const ToolCallPart(id: 'c', name: 'render_ui', arguments: smokeForm),
    );
    expect(result.isError, isFalse);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: UiSurfaceView(controller: controller, surfaceId: 's'),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Hello'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Luis');
    await tester.pumpAndSettle();
    final data = controller.surfaces.surfaces['s']!.data;
    expect(data.read('/name'), 'Luis');
  });

  testWidgets(
    'a local model answers and calls a tool',
    (tester) async {
      final watch = Stopwatch()..start();
      final model = await LocalModel.open(benchModel);
      benchReport('load', {'ms': watch.elapsedMilliseconds});
      addTearDown(model.close);
      const options = GenerationOptions(maxOutputTokens: 60, temperature: 0);
      final answer = await model
          .generate(
            ModelRequest(
              messages: [Message.user('Name one bird.')],
              options: options,
            ),
          )
          .toList();
      expect(answer.whereType<TextDelta>(), isNotEmpty);
      final events = await model
          .generate(
            ModelRequest(
              messages: [Message.user('Set a timer for 5 minutes.')],
              tools: benchTools,
              options: options,
            ),
          )
          .toList();
      final call = events.whereType<ToolCallEvent>().single.call;
      expect(call.name, 'set_timer');
      expect(call.arguments, {'minutes': 5});
      benchReport('smoke', {'ms': watch.elapsedMilliseconds});
    },
    skip: benchModel.isEmpty,
    timeout: const Timeout(Duration(minutes: 5)),
  );
}
