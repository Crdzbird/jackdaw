import 'package:libs_bench_kit/src/local_answer.dart';

/// A library that runs a GGUF model on this machine.
abstract interface class LocalLibrary {
  /// Answers [messages], pairs of role and text, with the likeliest tokens,
  /// at most [maxTokens], and as JSON that matches [schema] when given.
  Future<LocalAnswer> answer(
    List<(String, String)> messages, {
    required int maxTokens,
    Map<String, Object?>? schema,
  });

  /// Frees the model.
  Future<void> close();
}
