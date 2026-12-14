import 'dart:math' as math;
import 'dart:typed_data';

import 'platform/zlib_codec.dart';

/// Pure-Dart RGBA (4 bytes/pixel) -> PNG encoder yang aman dijalankan di Isolate.
Uint8List encodeRgbaToPng(Uint8List rgba, int width, int height) {
  final expectedLength = width * height * 4;
  if (rgba.length != expectedLength) {
    throw ArgumentError(
      'Panjang byte RGBA (${rgba.length}) tidak sesuai $width x $height x 4 ($expectedLength).',
    );
  }

  // Filter type 0 (None) per scanline: (1 + width * 4) * height bytes.
  final rowBytes = width * 4;
  final rawScanlines = Uint8List((1 + rowBytes) * height);
  for (var y = 0; y < height; y++) {
    final dstOffset = y * (1 + rowBytes);
    rawScanlines[dstOffset] = 0;
    rawScanlines.setRange(
      dstOffset + 1,
      dstOffset + 1 + rowBytes,
      rgba,
      y * rowBytes,
    );
  }

  final compressed = encodeZlibBytes(rawScanlines);

  final out = BytesBuilder(copy: false);
  // PNG Signature
  out.add(const [137, 80, 78, 71, 13, 10, 26, 10]);

  // IHDR (13 bytes)
  final ihdr = ByteData(13)
    ..setUint32(0, width)
    ..setUint32(4, height)
    ..setUint8(8, 8) // bit depth
    ..setUint8(9, 6) // color type 6 = RGBA
    ..setUint8(10, 0) // compression
    ..setUint8(11, 0) // filter
    ..setUint8(12, 0); // interlace
  _writeChunk(out, 'IHDR', ihdr.buffer.asUint8List());

  // IDAT
  _writeChunk(out, 'IDAT', compressed);

  // IEND
  _writeChunk(out, 'IEND', Uint8List(0));

  return out.toBytes();
}

void _writeChunk(BytesBuilder out, String type, Uint8List data) {
  final lengthBytes = ByteData(4)..setUint32(0, data.length);
  out.add(lengthBytes.buffer.asUint8List());

  final typeBytes = Uint8List.fromList(type.codeUnits);
  out.add(typeBytes);
  out.add(data);

  final crc = _crc32(typeBytes, data);
  final crcBytes = ByteData(4)..setUint32(0, crc);
  out.add(crcBytes.buffer.asUint8List());
}

final Uint32List _crcTable = _buildCrcTable();

Uint32List _buildCrcTable() {
  final table = Uint32List(256);
  for (var n = 0; n < 256; n++) {
    var c = n;
    for (var k = 0; k < 8; k++) {
      if ((c & 1) != 0) {
        c = 0xedb88320 ^ (c >>> 1);
      } else {
        c = c >>> 1;
      }
    }
    table[n] = c;
  }
  return table;
}

int _crc32(Uint8List typeBytes, Uint8List data) {
  var crc = 0xffffffff;
  for (final b in typeBytes) {
    crc = _crcTable[(crc ^ b) & 0xff] ^ (crc >>> 8);
  }
  for (final b in data) {
    crc = _crcTable[(crc ^ b) & 0xff] ^ (crc >>> 8);
  }
  return (crc ^ 0xffffffff) & 0xffffffff;
}

/// Menghasilkan citra sampel hewan sintetis (kucing oranye di atas rumput & langit)
/// untuk fitur "Coba Sampel Cepat" sebelum dataset Anggota 3 tersedia.
Uint8List generateSampleAnimalPng({int width = 512, int height = 384}) {
  final rgba = Uint8List(width * height * 4);
  final cx = width * 0.5;
  final bodyCy = height * 0.64;
  final headCy = height * 0.38;

  for (var y = 0; y < height; y++) {
    final ny = y / height;
    for (var x = 0; x < width; x++) {
      final nx = x / width;
      final idx = (y * width + x) * 4;

      // Latar langit biru lembut di atas, rumput hijau di bawah
      int r;
      int g;
      int b;
      if (ny < 0.55) {
        final t = (ny / 0.55).clamp(0.0, 1.0);
        r = (186 + t * 30).round();
        g = (226 + t * 18).round();
        b = (248 - t * 14).round();
      } else {
        final wave = math.sin(nx * 24.0) * 6.0;
        final t = ((ny - 0.55) / 0.45).clamp(0.0, 1.0);
        r = (76 - t * 18).round();
        g = (152 - t * 28 + wave).round().clamp(0, 255);
        b = (68 - t * 14).round();
      }

      // Badan kucing (elips)
      final dxBody = (x - cx) / (width * 0.19);
      final dyBody = (y - bodyCy) / (height * 0.24);
      final inBody = dxBody * dxBody + dyBody * dyBody <= 1.0;

      // Kepala kucing (lingkaran)
      final dxHead = (x - cx) / (width * 0.14);
      final dyHead = (y - headCy) / (height * 0.17);
      final inHead = dxHead * dxHead + dyHead * dyHead <= 1.0;

      // Telinga kiri & kanan (segitiga sederhana)
      final inLeftEar = _pointInTriangle(
        x.toDouble(),
        y.toDouble(),
        cx - width * 0.12,
        headCy - height * 0.04,
        cx - width * 0.14,
        headCy - height * 0.24,
        cx - width * 0.02,
        headCy - height * 0.13,
      );
      final inRightEar = _pointInTriangle(
        x.toDouble(),
        y.toDouble(),
        cx + width * 0.12,
        headCy - height * 0.04,
        cx + width * 0.14,
        headCy - height * 0.24,
        cx + width * 0.02,
        headCy - height * 0.13,
      );

      // Ekor melengkung sederhana
      final tailDx = (x - (cx + width * 0.20)) / (width * 0.09);
      final tailDy = (y - (bodyCy + height * 0.06)) / (height * 0.14);
      final tailDist = tailDx * tailDx + tailDy * tailDy;
      final inTail = tailDist <= 1.0 && tailDist >= 0.42 && x > cx + width * 0.13;

      if (inBody || inHead || inLeftEar || inRightEar || inTail) {
        // Warna bulu oranye kecokelatan dengan sedikit corak garis
        final stripe = ((x + y) % 28 < 7) ? -18 : 0;
        r = (232 + stripe).clamp(0, 255);
        g = (146 + stripe).clamp(0, 255);
        b = (68 + stripe ~/ 2).clamp(0, 255);

        // Bagian dada & moncong lebih terang
        final dxChest = (x - cx) / (width * 0.08);
        final dyChest = (y - (bodyCy - height * 0.02)) / (height * 0.14);
        if (dxChest * dxChest + dyChest * dyChest <= 1.0) {
          r = 250;
          g = 232;
          b = 205;
        }

        // Mata kiri & kanan
        final eyeY = headCy - height * 0.02;
        final eyeLeftDist = math.sqrt(
          (x - (cx - width * 0.05)) * (x - (cx - width * 0.05)) +
              (y - eyeY) * (y - eyeY),
        );
        final eyeRightDist = math.sqrt(
          (x - (cx + width * 0.05)) * (x - (cx + width * 0.05)) +
              (y - eyeY) * (y - eyeY),
        );
        if (eyeLeftDist < width * 0.018 || eyeRightDist < width * 0.018) {
          r = 22;
          g = 32;
          b = 44;
        }

        // Hidung merah muda
        final dxNose = x - cx;
        final dyNose = y - (headCy + height * 0.03);
        final noseDist = math.sqrt(dxNose * dxNose + dyNose * dyNose);
        if (noseDist < width * 0.013) {
          r = 216;
          g = 110;
          b = 120;
        }
      }

      rgba[idx] = r;
      rgba[idx + 1] = g;
      rgba[idx + 2] = b;
      rgba[idx + 3] = 255;
    }
  }

  return encodeRgbaToPng(rgba, width, height);
}

bool _pointInTriangle(
  double px,
  double py,
  double ax,
  double ay,
  double bx,
  double by,
  double cx,
  double cy,
) {
  final d1 = _sign(px, py, ax, ay, bx, by);
  final d2 = _sign(px, py, bx, by, cx, cy);
  final d3 = _sign(px, py, cx, cy, ax, ay);
  final hasNeg = (d1 < 0) || (d2 < 0) || (d3 < 0);
  final hasPos = (d1 > 0) || (d2 > 0) || (d3 > 0);
  return !(hasNeg && hasPos);
}

double _sign(
  double p1x,
  double p1y,
  double p2x,
  double p2y,
  double p3x,
  double p3y,
) {
  return (p1x - p3x) * (p2y - p3y) - (p2x - p3x) * (p1y - p3y);
}
