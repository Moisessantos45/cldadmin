import 'package:cldadmin/config/app_color.dart';
import 'package:flutter/material.dart';

class CustomElevatedButton extends StatelessWidget {
  final bool isLandscape;
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;

  const CustomElevatedButton({
    super.key,
    required this.isLandscape,
    required this.icon,
    required this.label,
    this.onPressed,
    this.isPrimary = true,
  });

  @override
  Widget build(BuildContext context) {
    if (isPrimary) {
      return Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColor.accentBlue, AppColor.secondaryBlue],
          ),
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: AppColor.accentBlue.withAlpha(50),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: ElevatedButton.icon(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            padding: EdgeInsets.symmetric(
              horizontal: isLandscape ? 14 : 18,
              vertical: isLandscape ? 8 : 12,
            ),
          ),
          icon: Icon(icon, color: AppColor.white, size: isLandscape ? 16 : 20),
          label: Text(
            label,
            style: TextStyle(
              color: AppColor.white,
              fontSize: isLandscape ? 13 : 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColor.darkGray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColor.white.withAlpha(30), width: 1),
      ),
      child: ElevatedButton.icon(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          padding: EdgeInsets.symmetric(
            horizontal: isLandscape ? 14 : 18,
            vertical: isLandscape ? 8 : 12,
          ),
        ),
        icon: Icon(
          icon,
          color: AppColor.white.withAlpha(200),
          size: isLandscape ? 16 : 20,
        ),
        label: Text(
          label,
          style: TextStyle(
            color: AppColor.white.withAlpha(200),
            fontSize: isLandscape ? 13 : 15,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
