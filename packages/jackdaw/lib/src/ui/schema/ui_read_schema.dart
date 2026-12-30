import 'dart:math';

import 'package:jackdaw/src/schema/schema.dart';
import 'package:jackdaw/src/ui/schema/ui_component_list_schema.dart';
import 'package:jackdaw/src/ui/schema/ui_component_schema.dart';
import 'package:jackdaw/src/ui/schema/ui_message_schema.dart';
import 'package:jackdaw/src/ui/schema/ui_schemas.dart';
import 'package:jackdaw/src/ui/schema/ui_value_schemas.dart';

/// How deeply calls may nest in a message from another agent.
const int _readCallDepth = 8;

/// The most components one message from another agent may carry.
const int uiReadComponents = 500;

/// The schema messages for the catalog of [schemas] are checked against
/// before they are applied.
///
/// It allows deeper calls than `UiSchemas.callDepth` and more components
/// than `UiSchemas.maxComponents`, which keep the grammar of a local model
/// small: another agent, or a model behind an API, may well write a
/// condition inside a condition inside a condition, and a screen written
/// as a tree easily has more than forty components.
Schema uiReadSchema(UiSchemas schemas) {
  final depth = max(_readCallDepth, schemas.callDepth);
  final limit = max(uiReadComponents, schemas.maxComponents);
  final catalog = schemas.catalog;
  final values = UiValueSchemas(catalog, maxChildren: limit);
  final component = uiComponentUnion(
    catalog,
    values,
    depth,
    uiAccessibilitySchema(values, depth),
  );
  return uiMessageSchema(catalog.id, uiComponentListSchema(component, limit));
}
