import '../../domain/contracts/history_repository.dart';
import '../mock_history_repository.dart';

HistoryRepository createDefaultHistoryRepository() {
  // TODO(Hari 5): Ganti menjadi LocalHistoryRepository() dari Anggota 3 untuk IO.
  return MockHistoryRepository();
}
