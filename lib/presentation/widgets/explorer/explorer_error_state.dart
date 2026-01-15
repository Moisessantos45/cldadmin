import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/presentation/widgets/action_elevated_button.dart';

class ExplorerErrorState extends StatelessWidget {
  final String error;
  final bool isLandscape;
  final VoidCallback onRetry;

  const ExplorerErrorState({
    super.key,
    required this.error,
    required this.isLandscape,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFFEF4444).withAlpha(20),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.error_outline,
              color: const Color(0xFFEF4444),
              size: isLandscape ? 40 : 52,
            ),
          ),
          SizedBox(height: isLandscape ? 12 : 20),
          Text(
            'Something went wrong',
            style: TextStyle(
              color: AppColor.white,
              fontSize: isLandscape ? 16 : 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            error,
            style: TextStyle(
              color: AppColor.white.withAlpha(150),
              fontSize: isLandscape ? 11 : 13,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: isLandscape ? 16 : 24),
          CustomElevatedButton(
            isLandscape: isLandscape,
            icon: Icons.refresh,
            label: "Retry",
            onPressed: onRetry,
          ),
        ],
      ),
    );
  }
}
