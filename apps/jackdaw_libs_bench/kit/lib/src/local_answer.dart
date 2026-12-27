/// One answer of a model on this machine.
final class LocalAnswer {
  /// Creates an answer.
  const new({
    required this.text,
    required this.tokens,
    required this.firstMicros,
    required this.totalMicros,
  });

  /// The text of the answer.
  final String text;

  /// How many tokens the model generated.
  final int tokens;

  /// Microseconds until the first text arrived.
  final int firstMicros;

  /// Microseconds until the answer ended.
  final int totalMicros;
}
