import 'dart:convert';
import 'dart:typed_data';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

Widget buildPlatformImage({
  required String path,
  BoxFit fit = BoxFit.cover,
  int? cacheWidth,
  required Widget fallback,
}) {
  if (path.startsWith('data:image/')) {
    final commaIdx = path.indexOf(',');
    if (commaIdx != -1) {
      try {
        final bytes = Uint8List.fromList(base64Decode(path.substring(commaIdx + 1)));
        return Image.memory(
          bytes,
          fit: fit,
          cacheWidth: cacheWidth,
          gaplessPlayback: true,
        );
      } catch (_) {
        return fallback;
      }
    }
  }
  return fallback;
}
