// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:animask/app.dart';
import 'package:animask/domain/contracts/grabcut_engine.dart';
import 'package:animask/domain/contracts/history_repository.dart';
import 'package:animask/domain/models/segmentation_models.dart';
import 'package:animask/stubs/mock_grabcut_engine.dart';
import 'package:animask/stubs/mock_history_repository.dart';
import 'package:animask/stubs/png_encoder.dart';
import 'package:animask/ui/screens/editor/editor_screen.dart';
import 'package:animask/ui/screens/result/result_screen.dart';
import 'package:animask/ui/theme/app_theme.dart';

Widget _wrapWithProviders(
  Widget child, {
  GrabCutEngine? engine,
}) {
  return MultiProvider(
    providers: [
      Provider<GrabCutEngine>(create: (_) => engine ?? MockGrabCutEngine()),
      Provider<HistoryRepository>(create: (_) => MockHistoryRepository()),
      ChangeNotifierProvider<HistoryChangeNotifier>(
        create: (_) => HistoryChangeNotifier(),
      ),
    ],
    child: child,
  );
}

void main() {
  test('mockEngineLabel membedakan IO Mock vs WebMockGrabCutEngine', () {
    expect(mockEngineLabel(MockGrabCutEngine()), 'Mode Simulasi (Mock)');
    expect(
      mockEngineLabel(WebMockGrabCutEngine()),
      'Mode Simulasi Web (Mock)',
    );
  });

  testWidgets(
    'AniMask boots to HomeScreen, shows Mock badge, and navigates all 3 tabs',
    (tester) async {
      await tester.pumpWidget(_wrapWithProviders(const AniMaskApp()));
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

      await tester.tap(find.text('Evaluasi'));
      await tester.pumpAndSettle();
      expect(find.text('Lab Evaluasi'), findsOneWidget);
      expect(find.text('Lab Evaluasi Segera Hadir'), findsOneWidget);

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(find.text('Riwayat Saya'), findsOneWidget);
      expect(find.text('Belum ada hasil tersimpan'), findsWidgets);
      expect(find.text('Segmentasi Foto Pertama'), findsOneWidget);
      expect(find.text('0 tersimpan • 25 sampel Pet siap uji'), findsOneWidget);
    },
  );

  testWidgets('WebMockGrabCutEngine menampilkan label Mode Simulasi Web (Mock)', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrapWithProviders(
        const AniMaskApp(),
        engine: WebMockGrabCutEngine(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mode Simulasi Web (Mock)'), findsOneWidget);
  });

  testWidgets(
    'HomeScreen, EditorScreen (MouseRegion), dan ResultScreen bebas overflow pada 360x640, 768x1024, dan 1280x800',
    (tester) async {
      final sampleBytes = generateSampleAnimalPng(width: 256, height: 192);
      final engine = MockGrabCutEngine();
      const box = BoundingBoxRect(
        left: 0.2,
        top: 0.15,
        right: 0.8,
        bottom: 0.85,
      );
      final segResult = (await tester.runAsync(
        () => engine.segmentWithRect(
          imageBytes: sampleBytes,
          rect: box,
        ),
      ))!;

      for (final size in const [
        Size(360, 640), // HP ringkas
        Size(768, 1024), // Tablet
        Size(1280, 800), // Desktop / Browser
      ]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        // 1. HomeScreen
        await tester.pumpWidget(_wrapWithProviders(const AniMaskApp()));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // 2. EditorScreen + MouseRegion(SystemMouseCursors.precise)
        await tester.pumpWidget(
          _wrapWithProviders(
            MaterialApp(
              theme: AppTheme.light,
              home: EditorScreen(
                imageBytes: sampleBytes,
                title: 'Kucing Uji',
                sourceLabel: 'Sampel Cepat',
                initialRect: box,
              ),
            ),
          ),
        );
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 50)),
        );
        await tester.pumpAndSettle();
        expect(find.text('Editor GrabCut'), findsOneWidget);
        expect(
          find.byWidgetPredicate(
            (w) => w is MouseRegion && w.cursor == SystemMouseCursors.precise,
          ),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        // 3. ResultScreen
        await tester.pumpWidget(
          _wrapWithProviders(
            MaterialApp(
              theme: AppTheme.light,
              home: ResultScreen(
                originalImageBytes: sampleBytes,
                segmentationResult: segResult,
                title: 'Kucing Uji',
                sourceLabel: 'Sampel Cepat',
                config: const SegmentationConfig(),
                strokeCount: 0,
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('Hasil Segmentasi'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }

      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    },
  );
}
