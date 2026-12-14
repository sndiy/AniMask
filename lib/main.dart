// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'domain/contracts/grabcut_engine.dart';
import 'domain/contracts/history_repository.dart';
import 'stubs/mock_grabcut_engine.dart';
import 'stubs/mock_history_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        // TODO(Hari 5): Ganti menjadi OpenCvGrabCutEngine() dari Anggota 1.
        Provider<GrabCutEngine>(create: (_) => MockGrabCutEngine()),
        // TODO(Hari 5): Ganti menjadi LocalHistoryRepository() dari Anggota 3.
        Provider<HistoryRepository>(create: (_) => MockHistoryRepository()),
        ChangeNotifierProvider<HistoryChangeNotifier>(
          create: (_) => HistoryChangeNotifier(),
        ),
      ],
      child: const AniMaskApp(),
    ),
  );
}
