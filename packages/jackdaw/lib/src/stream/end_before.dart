import 'dart:async';

/// Passes on the events of [source] before the first one that [isEnd]
/// accepts, then ends at once.
///
/// Unlike `takeWhile` it does not cancel [source] there. A response body
/// gets [grace] to end by itself, so its connection can serve the next
/// request, and is cancelled when it does not. Cancelling the returned
/// stream earlier cancels [source] right away.
Stream<T> endBefore<T>(
  Stream<T> source,
  bool Function(T event) isEnd, {
  Duration grace = const Duration(seconds: 1),
}) {
  late final StreamSubscription<T> subscription;
  late final StreamController<T> controller;
  Timer? limit;
  void accept(T event) {
    if (controller.isClosed) return;
    if (!isEnd(event)) return controller.add(event);
    limit = Zone.root.createTimer(grace, () => subscription.cancel().ignore());
    controller.close().ignore();
  }

  void fail(Object error, StackTrace trace) {
    if (!controller.isClosed) controller.addError(error, trace);
  }

  void finish() {
    limit?.cancel();
    if (!controller.isClosed) controller.close().ignore();
  }

  controller = StreamController<T>(
    sync: true,
    onListen: () =>
        subscription = source.listen(accept, onError: fail, onDone: finish),
    onPause: () => subscription.pause(),
    onResume: () => subscription.resume(),
    onCancel: () => controller.isClosed ? null : subscription.cancel(),
  );
  return controller.stream;
}
