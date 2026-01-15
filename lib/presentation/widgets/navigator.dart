import 'package:flutter/material.dart';
import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/presentation/provider/nav_provider.dart';
import 'package:cldadmin/presentation/screens/explorer.dart';
import 'package:cldadmin/presentation/screens/home.dart';
import 'package:cldadmin/presentation/screens/setting.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class CustomNavigator extends ConsumerWidget {
  const CustomNavigator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentPage = ref.watch(currentPageProvider);

    return Container(
      color: AppColor.primary,
      padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 8),
      child: Container(
        width: double.infinity,
        height: 60,
        decoration: BoxDecoration(
          color: AppColor.darkGray,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            IconButton(
              icon: Icon(
                Icons.home,
                color: currentPage == 0 ? AppColor.accentBlue : Colors.white70,
              ),
              onPressed: () {
                ref.read(currentPageProvider.notifier).state = 0;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => const HomeScreen()),
                );
              },
            ),
            IconButton(
              icon: Icon(
                Icons.folder_open,
                color: currentPage == 1 ? AppColor.accentBlue : Colors.white70,
              ),
              onPressed: () {
                ref.read(currentPageProvider.notifier).state = 1;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ExplorerScreen(),
                  ),
                );
              },
            ),
            IconButton(
              icon: Icon(
                Icons.settings,
                color: currentPage == 2 ? AppColor.accentBlue : Colors.white70,
              ),
              onPressed: () {
                ref.read(currentPageProvider.notifier).state = 2;
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
