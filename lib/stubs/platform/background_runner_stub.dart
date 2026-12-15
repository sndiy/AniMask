Future<T> runInBackground<T>(T Function() computation) async {
  // Pada Web/Browser tidak tersedia Isolate multi-core; beri jeda event loop
  // singkat agar UI sempat merender indikator proses sebelum eksekusi mock.
  await Future<void>.delayed(Duration.zero);
  return computation();
}
