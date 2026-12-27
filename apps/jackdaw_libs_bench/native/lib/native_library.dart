import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_native/jackdaw_native.dart';
import 'package:libs_bench_kit/libs_bench_kit.dart';

/// jackdaw_native with the settings of the bench.
final class NativeLibrary implements LocalLibrary {
  new _(this._model);

  /// Opens [model] on the GPU or on four threads.
  static Future<NativeLibrary> open(String model, {required bool gpu}) async =>
      NativeLibrary._(
        await LocalModel.open(
          model,
          options: LocalModelOptions(
            gpuLayers: gpu ? -1 : 0,
            session: const NativeSessionOptions(threads: 4),
          ),
        ),
      );

  final LocalModel _model;

  @override
  Future<LocalAnswer> answer(
    List<(String, String)> messages, {
    required int maxTokens,
    Map<String, Object?>? schema,
  }) async {
    final watch = Stopwatch()..start();
    final text = StringBuffer();
    var first = 0;
    await for (final event in _model.generate(
      ModelRequest(
        messages: [
          for (final (role, text) in messages)
            Message(role: Role.values.byName(role), parts: [TextPart(text)]),
        ],
        responseSchema: schema == null ? null : schemaFromJson(schema),
        options: GenerationOptions(temperature: 0, maxOutputTokens: maxTokens),
      ),
    )) {
      if (event is! TextDelta) continue;
      if (text.isEmpty) first = watch.elapsedMicroseconds;
      text.write(event.text);
    }
    return LocalAnswer(
      text: '$text',
      tokens: _model.stats.generatedTokens,
      firstMicros: first,
      totalMicros: watch.elapsedMicroseconds,
    );
  }

  @override
  Future<void> close() async => _model.close();
}
