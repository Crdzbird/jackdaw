import 'dart:typed_data';

import 'package:jackdaw/src/retrieval/dot_product.dart';
import 'package:test/test.dart';

void main() {
  test('every length is summed from the given start', () {
    for (var length = 0; length < 10; length++) {
      final query = Float32List.fromList([
        for (var i = 0; i < length; i++) i + 1,
      ]);
      final data = Float32List.fromList([
        ...[1000, 1000, 1000],
        for (var i = 0; i < length; i++) 2,
      ]);
      expect(dotProduct(query, data, 3), length * (length + 1));
    }
  });
}
