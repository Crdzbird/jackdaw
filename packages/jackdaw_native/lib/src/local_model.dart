import 'dart:io';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_native/src/download/model_download_progress.dart';
import 'package:jackdaw_native/src/download/model_downloader.dart';
import 'package:jackdaw_native/src/download/model_file.dart';
import 'package:jackdaw_native/src/local_model_options.dart';
import 'package:jackdaw_native/src/local_request.dart';
import 'package:jackdaw_native/src/native/native_model.dart';
import 'package:jackdaw_native/src/native/native_session.dart';
import 'package:jackdaw_native/src/native/native_stats.dart';

/// A model that runs a GGUF model on the device.
///
/// Inference happens on a native worker thread. Response schemas and tools
/// are compiled to a grammar, so the model can only write JSON or tool
/// calls that match them. Consecutive turns reuse the cached prompt prefix.
final class LocalModel implements PreparableModel {
  new _(this.id, this._model, this._session);

  /// Loads the model at [path]; the file is read off the calling isolate.
  static Future<LocalModel> open(
    String path, {
    LocalModelOptions options = const LocalModelOptions(),
  }) async {
    final model = await NativeModel.load(
      path,
      gpuLayers: options.gpuLayers,
      mmap: options.mmap,
    );
    final session = NativeSession(model, options: options.session);
    final name = Uri.file(path).pathSegments.last;
    return LocalModel._('local/$name', model, session);
  }

  /// Loads [model], by default Qwen2.5 1.5B Instruct, from [directory],
  /// where a [ModelDownloader] puts it first; [onProgress] follows that.
  static Future<LocalModel> download(
    Directory directory, {
    ModelFile model = ModelFile.qwen25Instruct,
    void Function(ModelDownloadProgress progress)? onProgress,
    LocalModelOptions options = const LocalModelOptions(),
  }) async {
    final file = await ModelDownloader(directory)
        .fetch(model, onProgress: onProgress);
    return await open(file.path, options: options);
  }

  @override
  final String id;

  final NativeModel _model;
  final NativeSession _session;
  Preparation? _preparation;

  /// Exact number of tokens [text] occupies for this model.
  int countTokens(String text) => _model.countTokens(text);

  /// Counts and timings of the last finished generation.
  NativeStats get stats => _session.stats;

  /// Completes once the requests started so far have stopped natively.
  Future<void> get idle => _session.idle;

  /// Writes what the model has read so far, such as a long system prompt,
  /// to [file], so [loadState] can spare a later run reading it again.
  Future<void> saveState(File file) => _session.save(file.path);

  /// Restores what [saveState] wrote to [file], and returns the number of
  /// tokens restored, or 0 when it is missing or from another model.
  Future<int> loadState(File file) {
    _preparation?.makeWay(const []).ignore();
    return _session.load(file.path);
  }

  @override
  Stream<ModelEvent> generate(ModelRequest request) {
    final messages = localPrompt(request);
    _preparation?.makeWay(messages).ignore();
    final events = startLocal(_model, _session, messages, request);
    return request.tools.isEmpty ? events : events.transform(ToolCallDecoder());
  }

  @override
  Future<void> prepare(ModelRequest request) {
    final ahead = preparationRequest(request);
    final messages = localPrompt(ahead);
    final events = startLocal(_model, _session, messages, ahead);
    return (_preparation = Preparation(messages, events)).finished;
  }

  /// Frees the model, which must not be used after.
  void close() {
    _session.dispose();
    _model.dispose();
  }
}
