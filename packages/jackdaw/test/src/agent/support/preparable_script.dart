import 'package:jackdaw/jackdaw.dart';

/// A model that only records what it is asked to prepare.
final class PreparableScript implements PreparableModel {
  /// Requests to prepare, oldest first.
  final List<ModelRequest> prepared = [];

  @override
  String get id => 'test/preparable';

  @override
  Stream<ModelEvent> generate(ModelRequest request) => const Stream.empty();

  @override
  Future<void> prepare(ModelRequest request) async => prepared.add(request);
}
