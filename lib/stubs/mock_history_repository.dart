import 'dart:io';

import 'package:flutter/foundation.dart';

import '../domain/contracts/history_repository.dart';
import '../domain/models/history_item.dart';

/// Notifier ringan untuk menyinkronkan tampilan Beranda & Riwayat saat
/// item riwayat ditambah atau dihapus.
class HistoryChangeNotifier extends ChangeNotifier {
  void notifyChanged() => notifyListeners();
}

/// Stub in-memory sementara untuk [HistoryRepository] sebelum implementasi
/// persisten Anggota 3 (`LocalHistoryRepository`) terintegrasi di Hari 5.
class MockHistoryRepository implements HistoryRepository {
  final List<HistoryItem> _items = [];

  @override
  Future<List<HistoryItem>> getAll() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<void> save(HistoryItem item) async {
    _items.removeWhere((existing) => existing.id == item.id);
    _items.insert(0, item);
  }

  @override
  Future<void> delete(String id) async {
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return;
    final removed = _items.removeAt(index);
    await _deleteLocalFileIfExists(removed.resultImagePath);
    if (removed.thumbnailImagePath != removed.resultImagePath) {
      await _deleteLocalFileIfExists(removed.thumbnailImagePath);
    }
  }

  @override
  Future<void> clearAll() async {
    final snapshot = List<HistoryItem>.from(_items);
    _items.clear();
    for (final item in snapshot) {
      await _deleteLocalFileIfExists(item.resultImagePath);
      if (item.thumbnailImagePath != item.resultImagePath) {
        await _deleteLocalFileIfExists(item.thumbnailImagePath);
      }
    }
  }

  Future<void> _deleteLocalFileIfExists(String path) async {
    if (path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Abaikan kegagalan hapus file sementara di mode stub.
    }
  }
}
