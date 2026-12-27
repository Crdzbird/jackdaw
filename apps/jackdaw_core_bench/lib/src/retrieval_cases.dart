import 'dart:math';
import 'dart:typed_data';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_core_bench/src/measure.dart';

/// Times the pure Dart vector index on 10,000 vectors of 384 components.
Future<void> retrievalCases() async {
  final random = Random(7);
  Float32List vector() => Float32List.fromList([
    for (var i = 0; i < 384; i++) random.nextDouble() - 0.5,
  ]);
  final index = FlatVectorIndex(384);
  await index.add({for (var i = 0; i < 10000; i++) 'doc$i': vector()});
  final query = vector();
  await measure('flat_search_10k_x_384', () => index.search(query));
  final bytes = encodeFlatIndex(index);
  await measure(
    'flat_decode_10k_x_384',
    rounds: 20,
    () => decodeFlatIndex(bytes),
  );
}
