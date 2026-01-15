import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';

class ExplorerHeader extends StatelessWidget {
  final bool isLandscape;

  const ExplorerHeader({super.key, required this.isLandscape});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explorer',
              style: TextStyle(
                color: AppColor.white,
                fontSize: isLandscape ? 22 : 26,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Browse your media files',
              style: TextStyle(
                color: AppColor.white.withAlpha(150),
                fontSize: isLandscape ? 12 : 14,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColor.darkGray, AppColor.darkGray.withAlpha(180)],
            ),
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColor.black.withAlpha(40),
                blurRadius: 8,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Icon(
            Icons.folder_open,
            color: AppColor.accentBlue,
            size: isLandscape ? 22 : 26,
          ),
        ),
      ],
    );
  }
}
