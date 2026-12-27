import 'package:libs_bench_kit/libs_bench_kit.dart';
import 'package:llamadart/llamadart.dart';

/// llamadart with the settings of the bench.
final class LlamadartLibrary implements LocalLibrary {
  new _(this._engine);

  /// Opens [model] on the GPU or on four threads.
  static Future<LlamadartLibrary> open(
    String model, {
    required bool gpu,
  }) async => LlamadartLibrary._(
    await LlamaEngine.load(
      LlamaModel(ModelSource.path(model)),
      params: gpu
          ? const ModelParams()
          : const ModelParams(
              device: ComputeDevice.cpu,
              gpuLayers: 0,
              numberOfThreads: 4,
              numberOfThreadsBatch: 4,
            ),
    ),
  );

  final LlamaEngine _engine;

  @override
  Future<LocalAnswer> answer(
    List<(String, String)> messages, {
    required int maxTokens,
    Map<String, Object?>? schema,
  }) async {
    final watch = Stopwatch()..start();
    final text = StringBuffer();
    var first = 0;
    var tokens = 0;
    await for (final chunk in _engine.create(
      [
        for (final (role, text) in messages)
          LlamaChatMessage.fromText(
            role: LlamaChatRole.values.byName(role),
            text: text,
          ),
      ],
      params: GenerationParams(maxTokens: maxTokens, temp: 0, penalty: 1),
      responseFormat: schema == null
          ? null
          : {
              'type': 'json_schema',
              'json_schema': {'name': 'bird', 'schema': schema},
            },
    )) {
      final piece = chunk.text;
      if (text.isEmpty && piece.isNotEmpty) first = watch.elapsedMicroseconds;
      text.write(piece);
      tokens = chunk.usage?.completionTokens ?? tokens;
    }
    return LocalAnswer(
      text: '$text',
      tokens: tokens,
      firstMicros: first,
      totalMicros: watch.elapsedMicroseconds,
    );
  }

  @override
  Future<void> close() => _engine.dispose();
}
