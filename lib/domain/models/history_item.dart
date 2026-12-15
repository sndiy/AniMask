class HistoryItem {
  final String id;
  final String title;
  final String sourceLabel; // 'Kamera' atau 'Galeri'
  final String resultImagePath;
  final String thumbnailImagePath;
  final int executionTimeMs;
  final int iterations;
  final int maxDimension;
  final DateTime createdAt;

  const HistoryItem({
    required this.id,
    required this.title,
    required this.sourceLabel,
    required this.resultImagePath,
    required this.thumbnailImagePath,
    required this.executionTimeMs,
    required this.iterations,
    required this.maxDimension,
    required this.createdAt,
  });
}
