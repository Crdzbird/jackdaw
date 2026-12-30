import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';

/// One line about the answer that [event] ended after [elapsed], which
/// says so when it was cut off at [limit] tokens.
String describeAnswer(
  DemoDevice device,
  FinishEvent event,
  Duration elapsed,
  int limit,
) => [
  device.describe(event.usage, elapsed),
  if (event.reason == FinishReason.length)
    'Cut off at the limit of $limit tokens.',
].join('. ');
