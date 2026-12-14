import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:animask/app.dart';
import 'package:animask/domain/contracts/grabcut_engine.dart';
import 'package:animask/domain/contracts/history_repository.dart';
import 'package:animask/stubs/mock_grabcut_engine.dart';
import 'package:animask/stubs/mock_history_repository.dart';

Widget _buildTestApp() {
  return MultiProvider(
    providers: [
      Provider<GrabCutEngine>(create: (_) => MockGrabCutEngine()),
      Provider<HistoryRepository>(create: (_) => MockHistoryRepository()),
      ChangeNotifierProvider<HistoryChangeNotifier>(
        create: (_) => HistoryChangeNotifier(),
      ),
    ],
    child: const AniMaskApp(),
  );
}

void main() {
  testWidgets(
    'AniMask boots to HomeScreen, shows Mock badge, and navigates all 3 tabs',
    (tester) async {
      await tester.pumpWidget(_buildTestApp());
      await tester.pumpAndSettle();

      expect(find.text('Halo, AniMask'), findsOneWidget);
      expect(find.text('Mode Simulasi (Mock)'), findsWidgets);
      expect(find.text('Mulai Segmentasi'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Lab Evaluasi Dataset'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Lab Evaluasi Dataset'), findsOneWidget);
      expect(find.text('Coba Sampel Cepat'), findsOneWidget);

      // Pindah ke tab Evaluasi
      await tester.tap(find.text('Evaluasi'));
      await tester.pumpAndSettle();
      expect(find.text('Lab Evaluasi'), findsOneWidget);
      expect(find.text('Lab Evaluasi Segera Hadir'), findsOneWidget);

      // Pindah ke tab Riwayat dan cek Empty State
      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Saya'), findsOneWidget);
      expect(find.text('Belum ada hasil tersimpan'), findsWidgets);
      expect(find.text('Segmentasi Foto Pertama'), findsOneWidget);
      expect(find.text('0 tersimpan • 25 sampel Pet siap uji'), findsOneWidget);
    },
  );

  testWidgets('HomeScreen renders cleanly on compact 360x640 viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    await tester.pumpWidget(_buildTestApp());
    await tester.pumpAndSettle();

    expect(find.text('Halo, AniMask'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
