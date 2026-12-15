import '../../domain/contracts/history_repository.dart';
import '../mock_history_repository.dart';

HistoryRepository createDefaultHistoryRepository() => WebMockHistoryRepository();
