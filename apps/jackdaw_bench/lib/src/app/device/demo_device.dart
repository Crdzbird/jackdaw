import 'package:jackdaw/jackdaw.dart';

/// What the demo needs from where it runs: a model on the device and
/// places to keep things. Phones and desktops use the native core and
/// files, the browser uses wllama and memory.
abstract interface class DemoDevice {
  /// The loaded model.
  LanguageModel get model;

  /// Counts the tokens of the chat, to keep it within the model's context.
  TokenCounter get counter;

  /// Where the chat is kept.
  SessionStore get sessions;

  /// The notes the user saved, oldest first.
  List<Object?> get notes;

  /// Keeps [notes] in place of the ones before.
  set notes(List<Object?> notes);

  /// Completes once the model has stopped working.
  Future<void> get idle;

  /// Forgets the chat [session].
  Future<void> forget(String session);

  /// Keeps what the model has processed of the prompt of the UI tab, so
  /// the next launch is quicker, where that is possible.
  Future<void> keepPrompt();

  /// Brings back what [keepPrompt] saved, on devices that can.
  Future<void> recallPrompt();

  /// One line about the answer that ended with [usage] after [elapsed].
  String describe(Usage usage, Duration elapsed);
}
