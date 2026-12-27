@TestOn('vm')
library;

import 'dart:convert';
import 'dart:io';

import 'package:jackdaw/io.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

void main() {
  late Directory dir;
  late FileSessionStore store;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('jackdaw_repair');
    store = FileSessionStore(dir);
    file = File('${dir.path}/s.jsonl');
  });

  tearDown(() => dir.deleteSync(recursive: true));

  Future<List<String>> texts() async => [
    for (final record in await store.load('s'))
      (record as MessageRecord).message.text,
  ];

  test('a journal torn at any byte reads and continues', () async {
    await store.append('s', MessageRecord(Message.user('uno')));
    final first = file.lengthSync();
    await store.append('s', MessageRecord(Message.user('ma\u00f1ana')));
    final whole = file.readAsBytesSync();
    for (var end = first; end <= whole.length; end++) {
      file.writeAsBytesSync(whole.sublist(0, end));
      final kept = end >= whole.length - 1;
      expect(await texts(), ['uno', if (kept) 'ma\u00f1ana'], reason: '$end');
      await store.append('s', MessageRecord(Message.user('tres')));
      await store.append('s', MessageRecord(Message.user('cuatro')));
      expect(await texts(), [
        'uno',
        if (kept) 'ma\u00f1ana',
        'tres',
        'cuatro',
      ], reason: '$end');
    }
  });

  test('records appended together read back in order', () async {
    await store.appendAll('s', [
      for (var i = 0; i < 3; i++) MessageRecord(Message.user('$i')),
    ]);
    await store.appendAll('s', const []);
    expect(await texts(), ['0', '1', '2']);
    expect(const LineSplitter().convert(file.readAsStringSync()), hasLength(3));
  });
}
