import 'package:jackdaw/src/ui/catalog/ui_catalog.dart';
import 'package:jackdaw/src/ui/schema/ui_message_schema.dart';
import 'package:jackdaw/src/ui/surface/ui_final_component.dart';
import 'package:jackdaw/src/ui/surface/ui_message_parts.dart';

/// The A2UI [message] as the final v1.0 writes it, for surfaces of
/// [catalog].
///
/// Messages of the v1.0 drafts, such as those in the sessions of older
/// versions, name the version `v1.0`, and `uiFinalComponent` tells what
/// changed in components. The metadata of a surface only holds extensions,
/// which jackdaw has none of, so it is left out. A message in its final
/// form is returned as it is.
Object? uiFinalMessage(Object? message, UiCatalog catalog) {
  if (message is! Map<String, Object?>) return message;
  final parts = uiMessageParts(message);
  if (parts == null) return message;
  final (kind, body) = parts;
  final last = _body(kind, body, catalog);
  final draft = message['version'] == 'v$uiProtocolVersion';
  if (!draft && identical(last, body)) return message;
  return {...message, if (draft) 'version': uiProtocolVersion, kind: last};
}

Map<String, Object?> _body(
  String kind,
  Map<String, Object?> body,
  UiCatalog catalog,
) {
  final list = body['components'];
  final components = list is List<Object?> ? _components(list, catalog) : list;
  final metadata = kind == 'createSurface' && body.containsKey('metadata');
  if (!metadata && identical(components, list)) return body;
  final last = {...body, 'components': ?components};
  if (metadata) last.remove('metadata');
  return last;
}

List<Object?> _components(List<Object?> list, UiCatalog catalog) {
  List<Object?>? changed;
  for (final (i, item) in list.indexed) {
    final last = uiFinalComponent(item, catalog);
    if (!identical(last, item)) (changed ??= [...list])[i] = last;
  }
  return changed ?? list;
}
