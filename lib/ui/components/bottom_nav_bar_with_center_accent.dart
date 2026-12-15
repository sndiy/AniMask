// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Bottom Navigation 3 tab (**Beranda** · **Evaluasi** [ikon tengah menonjol
/// `#0D9488`] · **Riwayat**) dengan `elevation: 0` dan border tipis 1px.
class BottomNavBarWithCenterAccent extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTabSelected;

  const BottomNavBarWithCenterAccent({
    super.key,
    required this.currentIndex,
    required this.onTabSelected,
  });

  void _handleTap(int index) {
    if (index != currentIndex) {
      HapticFeedback.selectionClick();
    }
    onTabSelected(index);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border, width: 1)),
      ),
      child: SafeArea(
        top: false,
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: AppBreakpoints.maxContentWidth,
            ),
            child: SizedBox(
              height: 68,
              child: Row(
                children: [
                  Expanded(
                    child: _SideTabItem(
                      label: 'Beranda',
                      icon: Icons.home_outlined,
                      activeIcon: Icons.home,
                      isSelected: currentIndex == 0,
                      onTap: () => _handleTap(0),
                    ),
                  ),
                  Expanded(
                    child: _CenterAccentTabItem(
                      label: 'Evaluasi',
                      isSelected: currentIndex == 1,
                      onTap: () => _handleTap(1),
                    ),
                  ),
                  Expanded(
                    child: _SideTabItem(
                      label: 'Riwayat',
                      icon: Icons.bookmark_outline,
                      activeIcon: Icons.bookmark,
                      isSelected: currentIndex == 2,
                      onTap: () => _handleTap(2),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SideTabItem extends StatelessWidget {
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;

  const _SideTabItem({
    required this.label,
    required this.icon,
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = isSelected ? AppColors.primary : AppColors.textMuted;

    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(isSelected ? activeIcon : icon, size: 22, color: color),
          const SizedBox(height: AppSpacing.xs),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isSelected ? AppColors.textPrimary : AppColors.textMuted,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}

class _CenterAccentTabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _CenterAccentTabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.lg,
              vertical: 6,
            ),
            decoration: BoxDecoration(
              color: isSelected ? AppColors.primaryDark : AppColors.primary,
              borderRadius: AppRadius.pillBorderRadius,
            ),
            child: Icon(
              isSelected ? Icons.analytics : Icons.analytics_outlined,
              size: 20,
              color: AppColors.surface,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: isSelected ? AppColors.primaryDark : AppColors.textPrimary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
