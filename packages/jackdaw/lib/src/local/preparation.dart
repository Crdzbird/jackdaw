import 'dart:async';

import 'package:jackdaw/src/model/model_event.dart';

/// Reading ahead that a local model is busy with.
final class Preparation {
  /// Runs [events], the answer to a `preparationRequest` rendered as
  /// [messages], and drops them.
  factory(List<(String, String)> messages, Stream<ModelEvent> events) =
      Preparation._;

  new _(this._messages, Stream<ModelEvent> events) {
    _reading = events.listen(
      null,
      onError: _finished.completeError,
      onDone: _finished.complete,
      cancelOnError: true,
    );
  }

  final List<(String, String)> _messages;
  final Completer<void> _finished = Completer();
  late final StreamSubscription<ModelEvent> _reading;

  /// Completes once the text is read, or the reading was given up.
  Future<void> get finished => _finished.future;

  /// Lets a request for [next] go ahead: stops reading unless [next] starts
  /// with the same messages and so needs what is being read.
  Future<void> makeWay(List<(String, String)> next) async {
    if (_finished.isCompleted || _leadsTo(next)) return;
    _finished.complete();
    await _reading.cancel();
  }

  bool _leadsTo(List<(String, String)> next) {
    final known = _messages.length - 1;
    if (next.length <= known) return false;
    for (var i = 0; i < known; i++) {
      if (_messages[i] != next[i]) return false;
    }
    return known > 0;
  }
}
