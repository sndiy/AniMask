import '../models/history_item.dart';

abstract class HistoryRepository {
  Future<List<HistoryItem>> getAll();
  Future<void> save(HistoryItem item);
  Future<void> delete(String id);
  Future<void> clearAll();
}
