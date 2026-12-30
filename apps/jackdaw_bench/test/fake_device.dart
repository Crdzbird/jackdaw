import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';

/// A device whose model is scripted.
final class FakeDevice implements DemoDevice {
  /// Creates a device that answers with [model].
  new(this.model);

  @override
  final LanguageModel model;

  @override
  List<Object?> notes = [];

  @override
  final SessionStore sessions = InMemorySessionStore();

  @override
  TokenCounter get counter => throw UnimplementedError();

  @override
  Future<void> get idle async {}

  @override
  Future<void> forget(String session) async {}

  @override
  Future<void> keepPrompt() async {}

  @override
  Future<void> recallPrompt() async {}

  @override
  String describe(Usage usage, Duration elapsed) => 'Done';
}
