import 'package:jackdaw/jackdaw.dart';

/// A model that calls a tool for a number of steps, then answers with a
/// number of text deltas, without any waiting.
final class ScriptedModel implements LanguageModel {
  /// Creates a model that makes [steps] tool calls of [calls] each.
  factory({int steps, int calls, int deltas}) = ScriptedModel._;

  new _({this.steps = 0, this.calls = 1, this.deltas = 1});

  /// How many times it asks for tools before it answers.
  final int steps;

  /// How many calls each of those steps holds.
  final int calls;

  /// How many text deltas the answer has.
  final int deltas;

  int _step = 0;

  @override
  String get id => 'bench/scripted';

  @override
  Stream<ModelEvent> generate(ModelRequest request) {
    final step = _step++;
    return Stream.fromIterable(step < steps ? _calls(step) : _answer());
  }

  Iterable<ModelEvent> _calls(int step) => [
    for (var i = 0; i < calls; i++)
      ToolCallEvent(
        ToolCallPart(id: '$step.$i', name: 'echo', arguments: {'text': 'a'}),
      ),
    const FinishEvent(reason: FinishReason.toolCalls),
  ];

  Iterable<ModelEvent> _answer() => [
    for (var i = 0; i < deltas; i++) const TextDelta('word '),
    const FinishEvent(reason: FinishReason.stop),
  ];
}
