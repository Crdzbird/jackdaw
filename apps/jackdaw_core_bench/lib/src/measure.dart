import 'dart:io';

/// Runs [body] until [rounds] rounds are timed, after a tenth as many
/// untimed ones, and prints the median and the 95th percentile.
Future<void> measure(
  String name,
  Future<void> Function() body, {
  int rounds = 200,
}) async {
  for (var i = 0; i < rounds ~/ 10 + 1; i++) {
    await body();
  }
  final times = <int>[];
  for (var i = 0; i < rounds; i++) {
    final watch = Stopwatch()..start();
    await body();
    times.add(watch.elapsedMicroseconds);
  }
  times.sort();
  final median = times[times.length ~/ 2];
  final high = times[(times.length * 95 ~/ 100).clamp(0, times.length - 1)];
  stdout.writeln('$name,$median,$high');
}
