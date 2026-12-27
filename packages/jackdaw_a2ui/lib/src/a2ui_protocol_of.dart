import 'package:a2ui_core/a2ui_core.dart';
import 'package:jackdaw/jackdaw.dart';

/// The A2UI version to send [processor]: its `defaultVersion` when it has
/// one. Without one, v1.0 when every catalog it holds is for v1.0, and v0.9
/// otherwise.
UiProtocol a2uiProtocolOf(MessageProcessor<ComponentApi> processor) {
  bool isFinal(A2uiProtocolVersion? version) =>
      version?.isAtLeast(A2uiProtocolVersion.v1_0) ?? false;
  final newest = switch (processor.defaultVersion) {
    final version? => isFinal(version),
    null =>
      processor.catalogs.isNotEmpty &&
          processor.catalogs.every((c) => isFinal(c.protocolVersion)),
  };
  return newest ? UiProtocol.v1_0 : UiProtocol.v0_9;
}
