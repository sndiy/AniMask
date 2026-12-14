// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'domain/contracts/grabcut_engine.dart';
import 'domain/contracts/history_repository.dart';
import 'stubs/mock_history_repository.dart';
import 'stubs/platform/grabcut_engine_factory.dart';
import 'stubs/platform/history_repository_factory.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(
    MultiProvider(
      providers: [
        // Menggunakan factory kondisional: IO -> Mock/OpenCV, Web -> WebMockGrabCutEngine.
        Provider<GrabCutEngine>(create: (_) => createDefaultGrabCutEngine()),
        // Menggunakan factory kondisional: IO -> Mock/Local, Web -> WebMockHistoryRepository.
        Provider<HistoryRepository>(
          create: (_) => createDefaultHistoryRepository(),
        ),
        ChangeNotifierProvider<HistoryChangeNotifier>(
          create: (_) => HistoryChangeNotifier(),
        ),
      ],
      child: const AniMaskApp(),
    ),
  );
}
