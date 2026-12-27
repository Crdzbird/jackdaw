import 'package:jackdaw/src/ui/catalog/ui_catalog.dart';

/// [message] with the id of [catalog] when it creates a surface without
/// naming one. A renderer that knows several catalogs cannot tell which
/// components such a surface uses.
Object? uiNameCatalog(Object? message, UiCatalog catalog) => switch (message) {
  {'createSurface': final Map<String, Object?> body}
      when message is Map<String, Object?> && body['catalogId'] == null =>
    {
      ...message,
      'createSurface': {...body, 'catalogId': catalog.id},
    },
  _ => message,
};
