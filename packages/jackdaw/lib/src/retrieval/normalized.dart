import 'dart:math' as math;
import 'dart:typed_data';

/// Returns a copy of [vector] scaled to length 1, so a dot product of two
/// normalized vectors is their cosine similarity. A zero vector stays zero.
Float32List normalized(Float32List vector) {
  final out = Float32List.fromList(vector);
  normalizeAt(out, 0, out.length);
  return out;
}

/// Scales the [length] components of [data] from [start] on to length 1, in
/// place.
void normalizeAt(Float32List data, int start, int length) {
  var sum = 0.0;
  for (var i = start; i < start + length; i++) {
    final x = data[i];
    sum += x * x;
  }
  if (sum == 0) return;
  final scale = 1 / math.sqrt(sum);
  for (var i = start; i < start + length; i++) {
    data[i] *= scale;
  }
}
