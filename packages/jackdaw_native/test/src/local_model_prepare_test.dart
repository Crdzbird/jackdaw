import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_native/jackdaw_native.dart';
import 'package:test/test.dart';

import 'model_fixture.dart';

ModelRequest _request(String rules, [String? question]) => ModelRequest(
  messages: [
    Message.system(rules * 40),
    if (question != null) Message.user(question),
  ],
  options: const GenerationOptions(maxOutputTokens: 4),
);

void main() {
  group('prepare', skip: testModelPath == null ? noModel : false, () {
    late LocalModel model;

    setUp(() async => model = await LocalModel.open(testModelPath!));
    tearDown(() => model.close());

    test('the next answer reuses what was read ahead', () async {
      await model.prepare(_request('You are terse. '));
      await model
          .generate(_request('You are terse. ', 'Name a bird.'))
          .drain<void>();
      expect(model.stats.reusedTokens, greaterThan(150));
    });

    test('a request sent meanwhile waits when it starts the same', () async {
      final ready = model.prepare(_request('You are terse. '));
      await model
          .generate(_request('You are terse. ', 'Name a bird.'))
          .drain<void>();
      await ready;
      expect(model.stats.reusedTokens, greaterThan(150));
    });

    test('any other request does not wait', () async {
      final ready = model.prepare(_request('You are terse. '));
      final events = await model
          .generate(_request('Answer in Spanish. ', 'Name a bird.'))
          .toList();
      await ready;
      expect(events.last, isA<FinishEvent>());
      expect(model.stats.reusedTokens, lessThan(150));
    });
  });
}
