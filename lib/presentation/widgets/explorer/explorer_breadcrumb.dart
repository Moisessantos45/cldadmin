import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';

class ExplorerBreadcrumb extends StatelessWidget {
  final List<String> segments;
  final bool isLandscape;
  final ValueChanged<int> onNavigate;

  const ExplorerBreadcrumb({
    super.key,
    required this.segments,
    required this.isLandscape,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(
        horizontal: isLandscape ? 12 : 14,
        vertical: isLandscape ? 10 : 12,
      ),
      decoration: BoxDecoration(
        color: AppColor.darkGray.withAlpha(180),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.white.withAlpha(15), width: 1),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: [
            _BreadcrumbItem(
              icon: Icons.home,
              label: 'Root',
              isActive: segments.isEmpty,
              onTap: () => onNavigate(-1),
              isLandscape: isLandscape,
            ),
            ...segments.asMap().entries.map((entry) {
              final index = entry.key;
              final segment = entry.value;
              final isLast = index == segments.length - 1;

              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.chevron_right,
                    color: AppColor.white.withAlpha(100),
                    size: isLandscape ? 16 : 18,
                  ),
                  _BreadcrumbItem(
                    label: segment,
                    isActive: isLast,
                    onTap: () => onNavigate(index),
                    isLandscape: isLandscape,
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _BreadcrumbItem extends StatelessWidget {
  final IconData? icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  final bool isLandscape;

  const _BreadcrumbItem({
    this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
    required this.isLandscape,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: isLandscape ? 8 : 10,
            vertical: isLandscape ? 4 : 6,
          ),
          decoration: BoxDecoration(
            color: isActive ? AppColor.accentBlue.withAlpha(30) : null,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (icon != null) ...[
                Icon(
                  icon,
                  color: isActive
                      ? AppColor.accentBlue
                      : AppColor.white.withAlpha(180),
                  size: isLandscape ? 14 : 16,
                ),
                const SizedBox(width: 4),
              ],
              Text(
                label,
                style: TextStyle(
                  color: isActive
                      ? AppColor.accentBlue
                      : AppColor.white.withAlpha(180),
                  fontSize: isLandscape ? 12 : 14,
                  fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
