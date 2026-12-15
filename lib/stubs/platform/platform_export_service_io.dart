import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:gal/gal.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'platform_export_exception.dart';

Future<PersistedHistoryPaths> persistHistoryImages({
  required String id,
  required Uint8List resultBytes,
  required Uint8List thumbnailBytes,
}) async {
  final docsDir = await getApplicationDocumentsDirectory();
  final historyDir = Directory('${docsDir.path}/animask_history');
  if (!await historyDir.exists()) {
    await historyDir.create(recursive: true);
  }

  final resultFile = File('${historyDir.path}/result_$id.png');
  await resultFile.writeAsBytes(resultBytes, flush: true);

  final thumbFile = File('${historyDir.path}/thumb_$id.png');
  await thumbFile.writeAsBytes(thumbnailBytes, flush: true);

  return PersistedHistoryPaths(
    resultPath: resultFile.path,
    thumbnailPath: thumbFile.path,
  );
}

Future<void> deleteLocalPathIfExists(String path) async {
  if (path.isEmpty || path.startsWith('data:')) return;
  try {
    final file = File(path);
    if (await file.exists()) {
      await file.delete();
    }
  } catch (_) {
    // Abaikan kegagalan hapus file lokal di mode stub.
  }
}

Future<String> saveImageToDevice({
  required Uint8List pngBytes,
  required String fileName,
}) async {
  if (defaultTargetPlatform == TargetPlatform.linux) {
    final savedPath = await _writeFallbackFile(pngBytes, fileName);
    return 'Gambar disimpan ke folder: $savedPath';
  }

  try {
    await Gal.putImageBytes(
      pngBytes,
      album: 'AniMask',
      name: fileName,
    );
    return 'Gambar berhasil disimpan ke Galeri (album AniMask).';
  } on GalException catch (e) {
    final message = switch (e.type) {
      GalExceptionType.permissionDenied =>
        'Izin akses galeri ditolak. Aktifkan izin penyimpanan/foto di Pengaturan perangkat.',
      GalExceptionType.notEnoughSpace =>
        'Ruang penyimpanan tidak mencukupi untuk menyimpan gambar.',
      GalExceptionType.notSupportedFormat =>
        'Format gambar PNG tidak didukung oleh galeri perangkat ini.',
      GalExceptionType.unexpected =>
        'Gagal menyimpan ke galeri: ${e.platformException.message ?? e.type.message}',
    };
    throw PlatformExportException(message);
  } on MissingPluginException {
    final savedPath = await _writeFallbackFile(pngBytes, fileName);
    return 'Galeri sistem tidak tersedia; gambar disimpan ke: $savedPath';
  } on UnsupportedError {
    final savedPath = await _writeFallbackFile(pngBytes, fileName);
    return 'Galeri sistem tidak tersedia; gambar disimpan ke: $savedPath';
  } catch (e) {
    throw PlatformExportException('Gagal menyimpan gambar: $e');
  }
}

Future<String?> shareImage({
  required Uint8List pngBytes,
  required String title,
  required String fileName,
}) async {
  try {
    final tempDir = await getTemporaryDirectory();
    final file = File('${tempDir.path}/$fileName.png');
    await file.writeAsBytes(pngBytes, flush: true);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: 'image/png')],
        text: 'Hasil segmentasi hewan dengan AniMask (GrabCut)',
        title: title,
      ),
    );
    return null;
  } on MissingPluginException {
    final savedPath = await _writeFallbackFile(pngBytes, fileName);
    return 'Dialog bagikan tidak tersedia di platform ini. Gambar disimpan ke: $savedPath';
  } on UnsupportedError {
    final savedPath = await _writeFallbackFile(pngBytes, fileName);
    return 'Dialog bagikan tidak tersedia di platform ini. Gambar disimpan ke: $savedPath';
  } catch (e) {
    throw PlatformExportException('Gagal membuka dialog bagikan: $e');
  }
}

Future<String> _writeFallbackFile(Uint8List pngBytes, String fileName) async {
  final dir =
      await getDownloadsDirectory() ?? await getApplicationDocumentsDirectory();
  if (!await dir.exists()) {
    await dir.create(recursive: true);
  }
  final outFile = File('${dir.path}/$fileName.png');
  await outFile.writeAsBytes(pngBytes, flush: true);
  return outFile.path;
}
