import 'dart:io';

import 'package:jackdaw_core_bench/src/agent_cases.dart';
import 'package:jackdaw_core_bench/src/network_cases.dart';
import 'package:jackdaw_core_bench/src/retrieval_cases.dart';
import 'package:jackdaw_core_bench/src/text_cases.dart';

/// Prints one line per case: name, median and 95th percentile in
/// microseconds.
Future<void> main() async {
  await agentCases();
  await retrievalCases();
  await textCases();
  await networkCases();
  exit(0);
}
