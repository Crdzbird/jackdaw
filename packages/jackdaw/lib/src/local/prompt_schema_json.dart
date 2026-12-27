import 'package:jackdaw/src/schema/schema.dart';

/// The JSON Schema document a local model reads for [schema], with each
/// [SummarizedSchema] written as its summary.
///
/// It leaves out what the grammar enforces and the model gains nothing
/// from: that other keys are refused, and which keys are required when all
/// of them are. A shorter prompt starts to answer sooner.
Map<String, Object?> promptSchemaJson(Schema schema) => switch (schema) {
  SummarizedSchema(:final summary) => {'description': summary},
  ObjectSchema(:final required, :final properties, :final additionalProperties)
      when !additionalProperties =>
    schema.toJsonWith(promptSchemaJson)
      ..remove('additionalProperties')
      ..removeWhere(
        (key, _) => key == 'required' && required.length == properties.length,
      ),
  _ => schema.toJsonWith(promptSchemaJson),
};
