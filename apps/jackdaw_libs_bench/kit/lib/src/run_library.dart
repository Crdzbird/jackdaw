import 'dart:io';

import 'package:libs_bench_kit/src/chat_answers.dart';
import 'package:libs_bench_kit/src/library_cases.dart';
import 'package:libs_bench_kit/src/trust_local.dart';

/// Times [cases] against the server whose port is the first of [args] and
/// prints a line for each: name, median and 95th percentile in
/// microseconds, and at the end the memory the process needed.
Future<void> runLibrary(List<String> args, LibraryCases cases) async {
  HttpOverrides.global = TrustLocal();
  Uri at(String name) => Uri.parse('https://localhost:${args.single}/$name/v1');
  await _time('short', 200, cases.stream(at('short')));
  await _time('stream', 60, cases.stream(at('stream')));
  var used = 0;
  final tools = cases.tools(at('tools'), () => used++);
  await _time('tools', 60, () async {
    used = 0;
    final text = await tools();
    if (used != toolRounds) throw StateError('the tool ran $used times');
    return text;
  });
  stdout.writeln('memory,${ProcessInfo.maxRss ~/ 1024},0');
  exit(0);
}

Future<void> _time(
  String name,
  int rounds,
  Future<String> Function() body,
) async {
  final expected = answerText(answers[name]!).trim();
  final times = <int>[];
  for (var i = -rounds ~/ 4; i < rounds; i++) {
    final watch = Stopwatch()..start();
    final text = await body();
    if (i >= 0) times.add(watch.elapsedMicroseconds);
    if (text.trim() != expected) throw StateError('$name answered "$text"');
  }
  times.sort();
  stdout.writeln('$name,${times[rounds ~/ 2]},${times[rounds * 95 ~/ 100]}');
}
