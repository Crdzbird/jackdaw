import 'dart:async';

import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

void main() {
  const read = [('system', 'Be brief.'), ('user', '')];
  late StreamController<ModelEvent> events;
  late Preparation reading;

  setUp(() {
    events = StreamController();
    reading = Preparation(read, events.stream);
  });

  test('a preparation request asks for one token and keeps the rest', () {
    final ahead = preparationRequest(
      ModelRequest(
        messages: [Message.system('Be brief.')],
        responseSchema: const Schema.boolean(),
      ),
    );
    expect(ahead.messages.map((m) => m.text), ['Be brief.', '']);
    expect(ahead.options.maxOutputTokens, 1);
    expect(ahead.responseSchema, isA<BooleanSchema>());
  });

  test('it finishes when the model has read everything', () async {
    await events.close();
    await reading.finished;
    await reading.makeWay(const [('user', 'Hi')]);
  });

  test('it passes on the error of the model', () async {
    final failed = expectLater(reading.finished, throwsStateError);
    events.addError(StateError('no memory'));
    await failed;
  });

  test('a request that starts the same way waits for it', () async {
    await reading.makeWay(const [('system', 'Be brief.'), ('user', 'Hi')]);
    expect(events.hasListener, isTrue);
    await events.close();
    await reading.finished;
  });

  test('any other request stops it', () async {
    await reading.makeWay(const [('system', 'Be long.'), ('user', 'Hi')]);
    expect(events.hasListener, isFalse);
    await reading.finished;
  });

  test('a shorter request stops it, and so does one after nothing', () async {
    await reading.makeWay(const []);
    expect(events.hasListener, isFalse);
    final empty = StreamController<ModelEvent>();
    await Preparation(const [('user', '')], empty.stream).makeWay(read);
    expect(empty.hasListener, isFalse);
  });
}
