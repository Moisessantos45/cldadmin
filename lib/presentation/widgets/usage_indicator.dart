import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';

class UsageIndicator extends StatelessWidget {
  final IconData icon;
  final String title;
  final String usageText;
  final double percentage;
  final bool isLandscape;

  const UsageIndicator({
    super.key,
    required this.icon,
    required this.title,
    required this.usageText,
    required this.percentage,
    this.isLandscape = false,
  });

  Color _getProgressColor() {
    if (percentage < 0.7) {
      return const Color(0xFF10B981); // Green
    } else if (percentage < 0.9) {
      return const Color(0xFFF59E0B); // Amber
    } else {
      return const Color(0xFFEF4444); // Red
    }
  }

  @override
  Widget build(BuildContext context) {
    final progressColor = _getProgressColor();

    return Container(
      padding: EdgeInsets.all(isLandscape ? 12 : 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.darkGray, AppColor.darkGray.withAlpha(200)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.white.withAlpha(25), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withAlpha(40),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(isLandscape ? 6 : 8),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [progressColor, progressColor.withAlpha(180)],
                  ),
                  borderRadius: BorderRadius.circular(10),
                  boxShadow: [
                    BoxShadow(
                      color: progressColor.withAlpha(60),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  icon,
                  color: AppColor.white,
                  size: isLandscape ? 16 : 18,
                ),
              ),
              SizedBox(width: isLandscape ? 8 : 12),
              Text(
                title,
                style: TextStyle(
                  color: AppColor.white,
                  fontSize: isLandscape ? 13 : 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          SizedBox(height: isLandscape ? 12 : 16),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Stack(
              children: [
                Container(
                  height: isLandscape ? 8 : 10,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColor.white.withAlpha(30),
                  ),
                ),
                FractionallySizedBox(
                  widthFactor: percentage.clamp(0.0, 1.0),
                  child: Container(
                    height: isLandscape ? 8 : 10,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [progressColor, progressColor.withAlpha(200)],
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: progressColor.withAlpha(100),
                          blurRadius: 6,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: isLandscape ? 8 : 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                usageText,
                style: TextStyle(
                  color: AppColor.white.withAlpha(200),
                  fontSize: isLandscape ? 11 : 13,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: progressColor.withAlpha(40),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${(percentage * 100).toStringAsFixed(0)}%',
                  style: TextStyle(
                    color: progressColor,
                    fontSize: isLandscape ? 10 : 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
