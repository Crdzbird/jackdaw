import 'dart:convert';
import 'dart:io';

import 'package:jackdaw/io.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/describe_stats.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';
import 'package:jackdaw_bench/src/app/model_path.dart';
import 'package:jackdaw_native/jackdaw_native.dart';

/// Opens the model file given, or downloads the default model the first
/// time. [onStatus] follows it, with the part that is done when known.
Future<DemoDevice> openDevice(
  void Function(String text, double? done) onStatus,
) async {
  final folder = modelPath.isEmpty ? dataFolder : File(modelPath).parent.path;
  final sessions = Directory('$folder/sessions')..createSync(recursive: true);
  return NativeDevice(await _open(onStatus), sessions);
}

Future<LocalModel> _open(void Function(String, double?) onStatus) async {
  if (modelPath.isNotEmpty) return await LocalModel.open(modelPath);
  const qwen = ModelFile.qwen25Instruct;
  final model = await LocalModel.download(
    Directory(dataFolder),
    model: modelUrl.isEmpty ? qwen : qwen.from(modelUrl),
    onProgress: (progress) => progress.checking
        ? onStatus('Checking the download...', null)
        : onStatus(
            'Downloading Qwen2.5 1.5B Instruct, about 1.1 GB, once: '
            '${(progress.fraction * 100).floor()}%',
            progress.fraction,
          ),
  );
  onStatus('Loading the model...', null);
  return model;
}

/// The demo on a phone or a desktop: the native core, and files in a
/// folder of the app.
final class NativeDevice implements DemoDevice {
  /// Creates the device of [model], which keeps its files in [folder].
  new(this.model, this.folder);

  @override
  final LocalModel model;

  /// Where the chat and the notes are kept.
  final Directory folder;

  @override
  late final SessionStore sessions = FileSessionStore(folder);

  @override
  TokenCounter get counter => TokenCounter.fromText(model.countTokens);

  File get _notes => File('${folder.path}/notes.json');

  @override
  List<Object?> get notes => _notes.existsSync()
      ? jsonDecode(_notes.readAsStringSync()) as List<Object?>
      : const [];

  @override
  set notes(List<Object?> notes) =>
      _notes.writeAsStringSync(jsonEncode(notes), flush: true);

  @override
  Future<void> get idle => model.idle;

  @override
  Future<void> forget(String session) async {
    final journal = File('${folder.path}/$session.jsonl');
    if (journal.existsSync()) journal.deleteSync();
  }

  @override
  Future<void> keepPrompt() async {
    final file = uiStateFile(folder.path);
    if (!file.existsSync()) await model.saveState(file);
  }

  @override
  Future<void> recallPrompt() => model.loadState(uiStateFile(folder.path));

  @override
  String describe(Usage usage, Duration elapsed) => describeStats(model.stats);
}
