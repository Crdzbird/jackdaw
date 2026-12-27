import 'dart:typed_data';

/// The [length] little-endian 32-bit floats of [data] from byte [start].
///
/// On a [host] with the same byte order they are copied in one go, which
/// is much faster than reading them one by one.
Float32List readFloats(Uint8List data, int start, int length, {Endian? host}) {
  final floats = Float32List(length);
  if ((host ?? Endian.host) == Endian.little) {
    floats.buffer.asUint8List().setRange(0, length * 4, data, start);
    return floats;
  }
  final bytes = ByteData.sublistView(data, start);
  for (var i = 0; i < length; i++) {
    floats[i] = bytes.getFloat32(i * 4, Endian.little);
  }
  return floats;
}
