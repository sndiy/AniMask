// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../domain/contracts/grabcut_engine.dart';
import '../domain/contracts/history_repository.dart';
import '../domain/models/history_item.dart';
import '../ui/components/components.dart';
import '../ui/theme/app_colors.dart';
import '../ui/theme/app_spacing.dart';
import 'mock_grabcut_engine.dart';
import 'mock_history_repository.dart';
import 'platform/platform_file_image.dart';

/// Placeholder sementara untuk tab **Evaluasi** (milik Anggota 3)
/// agar aplikasi dapat dikompilasi dan diuji sebelum integrasi Hari 5.
class EvaluationPlaceholderScreen extends StatelessWidget {
  final VoidCallback onGoHome;

  const EvaluationPlaceholderScreen({
    super.key,
    required this.onGoHome,
  });

  @override
  Widget build(BuildContext context) {
    final mockLabel = mockEngineLabel(context.read<GrabCutEngine>());

    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.lg,
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Lab Evaluasi',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    if (mockLabel != null)
                      MetricPillBadge(
                        label: mockLabel,
                        tone: MetricBadgeTone.warning,
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: EmptyStateWidget(
                  icon: Icons.analytics_outlined,
                  title: 'Lab Evaluasi Segera Hadir',
                  subtitle:
                      'Modul uji kuantitatif 25 sampel Oxford-IIIT Pet (IoU, Dice Score, Precision, Recall, Pixel Accuracy, dan Export CSV) disiapkan di tahap integrasi Anggota 3.',
                  badge:
                      mockLabel != null
                          ? const MetricPillBadge(
                            label: 'Menunggu Modul Dataset & OpenCV',
                            tone: MetricBadgeTone.neutral,
                          )
                          : null,
                  actionLabel: 'Kembali ke Beranda',
                  onAction: onGoHome,
                  metadataText:
                      '25 sampel Oxford-IIIT Pet • Format CSV Laporan PCD',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Placeholder sementara untuk tab **Riwayat** (milik Anggota 3).
/// Membaca data dari [HistoryRepository] dan menampilkan Empty State
/// persis sesuai wireframe Layar 5 di `docs/02-DESIGN_SYSTEM.md`.
class HistoryPlaceholderScreen extends StatefulWidget {
  final VoidCallback onStartSegmentation;

  const HistoryPlaceholderScreen({
    super.key,
    required this.onStartSegmentation,
  });

  @override
  State<HistoryPlaceholderScreen> createState() =>
      _HistoryPlaceholderScreenState();
}

class _HistoryPlaceholderScreenState extends State<HistoryPlaceholderScreen> {
  List<HistoryItem> _items = const [];
  bool _loading = true;
  HistoryChangeNotifier? _notifier;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _notifier = context.read<HistoryChangeNotifier>()
        ..addListener(_loadHistory);
      _loadHistory();
    });
  }

  @override
  void dispose() {
    _notifier?.removeListener(_loadHistory);
    super.dispose();
  }

  Future<void> _loadHistory() async {
    final repo = context.read<HistoryRepository>();
    final items = await repo.getAll();
    if (!mounted) return;
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  Future<void> _deleteItem(String id) async {
    final repo = context.read<HistoryRepository>();
    final notifier = context.read<HistoryChangeNotifier>();
    await repo.delete(id);
    notifier.notifyChanged();
  }

  Future<void> _clearAll() async {
    final repo = context.read<HistoryRepository>();
    final notifier = context.read<HistoryChangeNotifier>();
    await repo.clearAll();
    notifier.notifyChanged();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(
            maxWidth: AppBreakpoints.maxContentWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.pageHorizontal,
                  AppSpacing.lg,
                  AppSpacing.pageHorizontal,
                  AppSpacing.sm,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Riwayat Saya',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                    ),
                    if (_items.isNotEmpty)
                      TextButton(
                        onPressed: _clearAll,
                        child: Text(
                          'Hapus Semua',
                          style: Theme.of(context).textTheme.labelMedium
                              ?.copyWith(color: AppColors.error),
                        ),
                      ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child:
                    _loading
                        ? const Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                        : _items.isEmpty
                        ? EmptyStateWidget(
                          icon: Icons.bookmark_outline,
                          title: 'Belum ada hasil tersimpan',
                          subtitle:
                              'Mulai segmentasi foto hewan pertamamu untuk menyimpannya di koleksi ini.',
                          actionLabel: 'Segmentasi Foto Pertama',
                          onAction: widget.onStartSegmentation,
                          metadataText: '0 tersimpan • 25 sampel Pet siap uji',
                        )
                        : ListView.separated(
                          padding: AppSpacing.pagePadding,
                          itemCount: _items.length,
                          separatorBuilder:
                              (_, _) => const SizedBox(height: AppSpacing.md),
                          itemBuilder: (context, index) {
                            final item = _items[index];
                            return _HistoryCard(
                              item: item,
                              onDelete: () => _deleteItem(item.id),
                            );
                          },
                        ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final HistoryItem item;
  final VoidCallback onDelete;

  const _HistoryCard({
    required this.item,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppRadius.cardBorderRadius,
        border: Border.all(color: AppColors.border, width: 1),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: AppRadius.chipBorderRadius,
            child: SizedBox(
              width: 60,
              height: 60,
              child: buildPlatformImage(
                path: item.thumbnailImagePath,
                fit: BoxFit.cover,
                cacheWidth: 256,
                fallback: Container(
                  color: AppColors.surfaceSubtle,
                  child: const Icon(
                    Icons.pets,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${item.title} (${item.sourceLabel})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                const SizedBox(height: AppSpacing.xs),
                Text(
                  '${item.maxDimension}px • Iterasi ${item.iterations}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          MetricPillBadge(label: '${item.executionTimeMs} ms'),
          const SizedBox(width: AppSpacing.xs),
          IconButton(
            onPressed: onDelete,
            icon: const Icon(
              Icons.delete_outline,
              color: AppColors.textMuted,
              size: 20,
            ),
            tooltip: 'Hapus riwayat',
          ),
        ],
      ),
    );
  }
}
