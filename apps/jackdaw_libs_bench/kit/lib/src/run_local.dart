import 'dart:convert';
import 'dart:io';

import 'package:libs_bench_kit/src/local_answer.dart';
import 'package:libs_bench_kit/src/local_library.dart';
import 'package:libs_bench_kit/src/local_prompts.dart';

/// Opens the model at the first of [args] with [open], on the GPU or, when
/// the second is `cpu`, on four threads, and prints the median of each
/// case. The number of rounds is the third of [args].
Future<void> runLocal(
  List<String> args,
  Future<LocalLibrary> Function(String model, {required bool gpu}) open,
) async {
  final [model, device, count] = args;
  final watch = Stopwatch()..start();
  final library = await open(model, gpu: device != 'cpu');
  await library.answer(const [('user', 'Hi')], maxTokens: 1);
  _print('load', watch.elapsedMicroseconds, 1);
  final rounds = int.parse(count);
  final long = <LocalAnswer>[];
  final json = <LocalAnswer>[];
  final next = <LocalAnswer>[];
  for (var i = 0; i < rounds; i++) {
    final asked = question(i, longQuestion);
    long.add(await library.answer(asked, maxTokens: 128));
    next.add(
      await library.answer([
        ...asked,
        ('assistant', long.last.text),
        const ('user', 'Make it shorter.'),
      ], maxTokens: 16),
    );
    json.add(
      await library.answer(
        question(rounds + i, jsonQuestion),
        maxTokens: 512,
        schema: birdSchema,
      ),
    );
    jsonDecode(json.last.text);
  }
  _print('first_text', _median(long, (a) => a.firstMicros), 1);
  _print('next_turn', _median(next, (a) => a.firstMicros), 1);
  _print('answer', _median(long, (a) => a.totalMicros), long.last.tokens);
  _print('json_first', _median(json, (a) => a.firstMicros), 1);
  _print('json', _median(json, (a) => a.totalMicros), json.last.tokens);
  _print('json_token', _median(json, _perToken), 1);
  _print('answer_token', _median(long, _perToken), 1);
  _print('memory', ProcessInfo.maxRss ~/ 1024, 1);
  stderr.writeln('${long.last.text}\n---\n${json.last.text}');
  await library.close();
  exit(0);
}

int _perToken(LocalAnswer answer) =>
    (answer.totalMicros - answer.firstMicros) ~/ answer.tokens;

void _print(String name, int value, int tokens) =>
    stdout.writeln('$name,$value,$tokens');

int _median(List<LocalAnswer> answers, int Function(LocalAnswer) read) =>
    (answers.map(read).toList()..sort())[answers.length ~/ 2];
