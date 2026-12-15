// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'stubs/placeholder_screens.dart';
import 'ui/components/components.dart';
import 'ui/screens/home/home_screen.dart';
import 'ui/theme/app_theme.dart';

class AniMaskApp extends StatelessWidget {
  const AniMaskApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AniMask',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const MainShellScreen(),
    );
  }
}

/// Kerangka navigasi 3 tab (**Beranda** · **Evaluasi** · **Riwayat**).
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  int _currentIndex = 0;

  void _selectTab(int index) {
    if (_currentIndex == index) return;
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: [
          HomeScreen(
            onOpenEvaluationTab: () => _selectTab(1),
            onOpenHistoryTab: () => _selectTab(2),
          ),
          // TODO(Hari 5): Ganti dengan EvaluationScreen dari Anggota 3.
          EvaluationPlaceholderScreen(
            onGoHome: () => _selectTab(0),
          ),
          // TODO(Hari 5): Ganti dengan HistoryScreen dari Anggota 3.
          HistoryPlaceholderScreen(
            onStartSegmentation: () => _selectTab(0),
          ),
        ],
      ),
      bottomNavigationBar: BottomNavBarWithCenterAccent(
        currentIndex: _currentIndex,
        onTabSelected: _selectTab,
      ),
    );
  }
}
