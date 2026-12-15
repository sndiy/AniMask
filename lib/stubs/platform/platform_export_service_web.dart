import 'dart:convert';
import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

import 'platform_export_exception.dart';

Future<PersistedHistoryPaths> persistHistoryImages({
  required String id,
  required Uint8List resultBytes,
  required Uint8List thumbnailBytes,
}) async {
  return PersistedHistoryPaths(
    resultPath: 'data:image/png;base64,${base64Encode(resultBytes)}',
    thumbnailPath: 'data:image/png;base64,${base64Encode(thumbnailBytes)}',
  );
}

Future<void> deleteLocalPathIfExists(String path) async {}

Future<String> saveImageToDevice({
  required Uint8List pngBytes,
  required String fileName,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            pngBytes,
            mimeType: 'image/png',
            name: '$fileName.png',
          ),
        ],
        fileNameOverrides: ['$fileName.png'],
        downloadFallbackEnabled: true,
      ),
    );
    return 'Gambar diunduh melalui browser ($fileName.png).';
  } catch (e) {
    throw PlatformExportException('Gagal mengunduh gambar di browser: $e');
  }
}

Future<String?> shareImage({
  required Uint8List pngBytes,
  required String title,
  required String fileName,
}) async {
  try {
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            pngBytes,
            mimeType: 'image/png',
            name: '$fileName.png',
          ),
        ],
        fileNameOverrides: ['$fileName.png'],
        text: 'Hasil segmentasi hewan dengan AniMask (GrabCut)',
        title: title,
        downloadFallbackEnabled: true,
      ),
    );
    return null;
  } catch (e) {
    throw PlatformExportException('Gagal membagikan gambar di browser: $e');
  }
}
