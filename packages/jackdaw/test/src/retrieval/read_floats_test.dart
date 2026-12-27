import 'dart:typed_data';

import 'package:jackdaw/src/retrieval/read_floats.dart';
import 'package:test/test.dart';

void main() {
  test('floats are read the same on hosts of either byte order', () {
    final bytes = ByteData(14)
      ..setFloat32(2, 1.5, Endian.little)
      ..setFloat32(6, -2, Endian.little)
      ..setFloat32(10, 0.25, Endian.little);
    final data = Uint8List.sublistView(bytes);
    for (final host in [null, Endian.little, Endian.big]) {
      expect(readFloats(data, 2, 3, host: host), [1.5, -2, 0.25]);
    }
  });
}
