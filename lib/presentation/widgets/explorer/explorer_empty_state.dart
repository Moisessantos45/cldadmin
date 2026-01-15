import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/presentation/widgets/action_elevated_button.dart';

class ExplorerEmptyState extends StatelessWidget {
  final bool isLandscape;
  final VoidCallback onUpload;

  const ExplorerEmptyState({
    super.key,
    required this.isLandscape,
    required this.onUpload,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: AppColor.darkGray.withAlpha(100),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.folder_off_outlined,
              color: AppColor.white.withAlpha(100),
              size: isLandscape ? 48 : 64,
            ),
          ),
          SizedBox(height: isLandscape ? 16 : 24),
          Text(
            'No files found',
            style: TextStyle(
              color: AppColor.white,
              fontSize: isLandscape ? 16 : 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'This folder is empty',
            style: TextStyle(
              color: AppColor.white.withAlpha(150),
              fontSize: isLandscape ? 12 : 14,
            ),
          ),
          SizedBox(height: isLandscape ? 16 : 24),
          CustomElevatedButton(
            isLandscape: isLandscape,
            icon: Icons.cloud_upload,
            label: "Upload files",
            onPressed: onUpload,
          ),
        ],
      ),
    );
  }
}
