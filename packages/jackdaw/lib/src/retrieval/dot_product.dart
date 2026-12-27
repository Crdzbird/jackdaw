import 'dart:typed_data';

/// Returns the dot product of [query] and as many components of [data] from
/// [start] on. Four sums run side by side, which processors do at once.
double dotProduct(Float32List query, Float32List data, int start) {
  final length = query.length;
  final whole = length - length % 4;
  var (a, b, c, d) = (0.0, 0.0, 0.0, 0.0);
  var i = 0;
  for (; i < whole; i += 4) {
    a += query[i] * data[start + i];
    b += query[i + 1] * data[start + i + 1];
    c += query[i + 2] * data[start + i + 2];
    d += query[i + 3] * data[start + i + 3];
  }
  for (; i < length; i++) {
    a += query[i] * data[start + i];
  }
  return a + b + c + d;
}
