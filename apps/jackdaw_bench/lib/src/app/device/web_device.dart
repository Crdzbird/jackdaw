import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';
import 'package:jackdaw_web/jackdaw_web.dart';

const _wllama = 'https://cdn.jsdelivr.net/npm/@wllama/wllama@4.1.0/esm';

/// Opens the model that the server of the page has as `model.gguf`; see
/// `tool/serve_web.dart`.
Future<DemoDevice> openDevice(
  void Function(String text, double? done) onStatus,
) async {
  onStatus('Loading the model into the browser...', null);
  return WebDevice(
    await WebLocalModel.open(
      modelUrl: '${Uri.base.resolve('model.gguf')}',
      moduleUrl: '$_wllama/index.js',
      wasmUrl: '$_wllama/wasm/wllama.wasm',
    ),
  );
}

/// The demo in the browser: wllama, and a chat and notes that last until
/// the page is closed.
final class WebDevice implements DemoDevice {
  /// Creates the device of [model].
  new(this.model);

  @override
  final WebLocalModel model;

  @override
  SessionStore sessions = InMemorySessionStore();

  @override
  List<Object?> notes = const [];

  @override
  TokenCounter get counter => TokenCounter.estimate();

  @override
  Future<void> get idle async {}

  @override
  Future<void> forget(String session) async =>
      sessions = InMemorySessionStore();

  @override
  Future<void> keepPrompt() async {}

  @override
  Future<void> recallPrompt() async {}

  @override
  String describe(Usage usage, Duration elapsed) {
    final tokens = usage.outputTokens ?? 0;
    final speed = tokens * 1000 / elapsed.inMilliseconds;
    return '$tokens tokens in ${elapsed.inMilliseconds} ms, '
        '${speed.toStringAsFixed(1)} tok/s with the prompt';
  }
}
