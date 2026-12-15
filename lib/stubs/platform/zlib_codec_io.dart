import 'dart:io';
import 'dart:typed_data';

Uint8List encodeZlibBytes(Uint8List data) {
  return Uint8List.fromList(zlib.encode(data));
}
