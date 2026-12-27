import 'dart:async';

import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

void main() {
  late StreamController<int> source;
  late bool cancelled;

  setUp(() {
    cancelled = false;
    source = StreamController(onCancel: () => cancelled = true);
  });

  Stream<int> untilZero() => endBefore(
    source.stream,
    (event) => event == 0,
    grace: const Duration(milliseconds: 40),
  );

  test('ends at the last event and lets the source finish', () async {
    final events = untilZero().toList();
    [1, 2, 0, 3].forEach(source.add);
    expect(await events, [1, 2]);
    expect(cancelled, isFalse);
    source.addError('late');
    await source.close();
    await Future<void>.delayed(const Duration(milliseconds: 60));
  });

  test('a source that goes on is cancelled', () async {
    final events = untilZero().toList();
    source.add(0);
    expect(await events, isEmpty);
    await Future<void>.delayed(const Duration(milliseconds: 80));
    expect(cancelled, isTrue);
  });

  test('cancelling early cancels the source at once', () async {
    source.add(1);
    expect(await untilZero().first, 1);
    expect(cancelled, isTrue);
  });

  test('errors, pauses and a normal end pass through', () async {
    final seen = <Object>[];
    final done = Completer<void>();
    final subscription = untilZero().listen(
      seen.add,
      onError: seen.add,
      onDone: done.complete,
    )..pause();
    source
      ..add(1)
      ..addError('broken');
    await Future<void>.delayed(Duration.zero);
    expect(seen, isEmpty);
    subscription.resume();
    await source.close();
    await done.future;
    await subscription.cancel();
    expect(seen, [1, 'broken']);
  });
}
