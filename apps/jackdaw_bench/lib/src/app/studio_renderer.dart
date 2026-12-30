import 'package:flutter/widgets.dart';
import 'package:jackdaw/jackdaw.dart';

/// One UI library behind the UI tab: it asks the model for a screen with
/// jackdaw and draws the result.
abstract interface class StudioRenderer {
  /// Asks [model] for a screen as the answer to [request] and shows it.
  Future<List<UiProblem>> generate(LanguageModel model, Message request);

  /// The screen built last.
  Widget view();

  /// Frees the library's controller.
  void dispose();
}
