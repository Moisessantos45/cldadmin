import 'package:cldadmin/config/app_color.dart';
import 'package:flutter/material.dart';

class CustomContentDialog extends StatelessWidget {
  final Widget child;

  const CustomContentDialog({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColor.darkGray,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      content: child,
    );
  }
}

Future<T?> showCustomDialog<T>({
  required BuildContext context,
  required Widget child,
}) {
  return showDialog<T>(
    context: context,
    builder: (_) => CustomContentDialog(child: child),
  );
}


  // void _showDeleteDialog(String publicId) {
  //   showDialog(
  //     context: context,
  //     builder: (context) => AlertDialog(
  //       backgroundColor: AppColor.darkGray,
  //       shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
  //       title: const Text(
  //         'Delete Resource',
  //         style: TextStyle(color: AppColor.white),
  //       ),
  //       content: const Text(
  //         'Are you sure you want to delete this resource? This action cannot be undone.',
  //         style: TextStyle(color: Colors.white70),
  //       ),
  //       actions: [
  //         TextButton(
  //           onPressed: () => Navigator.pop(context),
  //           child: Text(
  //             'Cancel',
  //             style: TextStyle(color: AppColor.white.withAlpha(180)),
  //           ),
  //         ),
  //         TextButton(
  //           onPressed: () {
  //             Navigator.pop(context);
  //             showGlobalSnackBar('Delete coming soon');
  //           },
  //           child: const Text(
  //             'Delete',
  //             style: TextStyle(color: Color(0xFFEF4444)),
  //           ),
  //         ),
  //       ],
  //     ),
  //   );
  // }

