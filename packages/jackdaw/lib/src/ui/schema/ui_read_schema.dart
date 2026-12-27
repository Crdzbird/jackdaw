import 'dart:math';

import 'package:jackdaw/src/schema/schema.dart';
import 'package:jackdaw/src/ui/schema/ui_component_list_schema.dart';
import 'package:jackdaw/src/ui/schema/ui_component_schema.dart';
import 'package:jackdaw/src/ui/schema/ui_message_schema.dart';
import 'package:jackdaw/src/ui/schema/ui_schemas.dart';

/// How deeply calls may nest in a message from another agent.
const int _readCallDepth = 8;

/// The schema messages for the catalog of [schemas] are checked against
/// before they are applied.
///
/// It allows deeper calls than `UiSchemas.callDepth`, which keeps the
/// grammar of a local model small: another agent, or a model behind an API,
/// may well write a condition inside a condition inside a condition.
Schema uiReadSchema(UiSchemas schemas) {
  final depth = max(_readCallDepth, schemas.callDepth);
  final UiSchemas(:catalog, :values, :maxComponents) = schemas;
  final component = uiComponentUnion(
    catalog,
    values,
    depth,
    uiAccessibilitySchema(values, depth),
  );
  return uiMessageSchema(
    catalog.id,
    uiComponentListSchema(component, maxComponents),
  );
}
