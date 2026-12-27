import 'package:jackdaw/src/model/language_model.dart';
import 'package:jackdaw/src/model/model_request.dart';

/// A model that can read the start of a conversation before it is needed,
/// as models that run on the device can.
abstract interface class PreparableModel implements LanguageModel {
  /// Reads the messages, tools and response schema of [request] ahead of
  /// time. A later request that starts the same way only reads the rest,
  /// so its answer begins sooner. A request that starts differently does
  /// not wait: the reading stops, and the returned future completes.
  Future<void> prepare(ModelRequest request);
}
