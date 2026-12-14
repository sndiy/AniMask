import 'dart:math' as math;
import 'dart:typed_data';

/// Encoder zlib pure-Dart (RFC 1950 + RFC 1951 stored blocks + Adler-32)
/// untuk platform non-IO (Web/Browser) tanpa ketergantungan `dart:io`.
Uint8List encodeZlibBytes(Uint8List data) {
  const maxBlockSize = 65535;
  final out = BytesBuilder(copy: false);

  // Zlib header: CMF = 0x78 (deflate, 32K window), FLG = 0x01 (no dict, FCHECK)
  out.add(const [0x78, 0x01]);

  if (data.isEmpty) {
    out.add(const [0x01, 0x00, 0x00, 0xff, 0xff]);
  } else {
    var offset = 0;
    while (offset < data.length) {
      final remaining = data.length - offset;
      final blockLen = math.min(maxBlockSize, remaining);
      final isFinal = offset + blockLen >= data.length;
      final nlen = (~blockLen) & 0xffff;

      out.add([
        isFinal ? 0x01 : 0x00,
        blockLen & 0xff,
        (blockLen >> 8) & 0xff,
        nlen & 0xff,
        (nlen >> 8) & 0xff,
      ]);
      out.add(Uint8List.sublistView(data, offset, offset + blockLen));
      offset += blockLen;
    }
  }

  // Trailing Adler-32 checksum (big-endian)
  const modAdler = 65521;
  var s1 = 1;
  var s2 = 0;
  for (final byte in data) {
    s1 = (s1 + byte) % modAdler;
    s2 = (s2 + s1) % modAdler;
  }
  final adler = (s2 << 16) | s1;
  out.add([
    (adler >> 24) & 0xff,
    (adler >> 16) & 0xff,
    (adler >> 8) & 0xff,
    adler & 0xff,
  ]);

  return out.toBytes();
}
