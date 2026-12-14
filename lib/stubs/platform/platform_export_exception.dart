class PlatformExportException implements Exception {
  final String message;

  const PlatformExportException(this.message);

  @override
  String toString() => message;
}

class PersistedHistoryPaths {
  final String resultPath;
  final String thumbnailPath;

  const PersistedHistoryPaths({
    required this.resultPath,
    required this.thumbnailPath,
  });
}
