import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';

class StatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color? iconBackgroundColor;
  final bool isLandscape;

  const StatCard({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
    this.iconBackgroundColor,
    this.isLandscape = false,
  });

  @override
  Widget build(BuildContext context) {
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
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: EdgeInsets.all(isLandscape ? 8 : 10),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  iconBackgroundColor ?? AppColor.accentBlue,
                  (iconBackgroundColor ?? AppColor.accentBlue).withAlpha(180),
                ],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: (iconBackgroundColor ?? AppColor.accentBlue).withAlpha(
                    80,
                  ),
                  blurRadius: 12,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: AppColor.white,
              size: isLandscape ? 18 : 22,
            ),
          ),
          SizedBox(height: isLandscape ? 8 : 12),
          Text(
            value,
            style: TextStyle(
              color: AppColor.white,
              fontSize: isLandscape ? 16 : 20,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: AppColor.white.withAlpha(180),
              fontSize: isLandscape ? 10 : 12,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}
