import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/presentation/provider/credentials_provider.dart';
import 'package:cldadmin/presentation/provider/user_notifier.dart';
import 'package:cldadmin/presentation/screens/setting.dart';
import 'package:cldadmin/presentation/widgets/widgets.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  bool _hasNavigated = false;

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _checkCredentialsAndNavigate();
    });
  }

  void _checkCredentialsAndNavigate() {
    if (_hasNavigated || !mounted) return;

    final creds = CredentialsService.credentials;
    if (creds.isEmpty) {
      _hasNavigated = true;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const SettingsScreen()),
      );
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '${bytes}B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)}KB';
    if (bytes < 1024 * 1024 * 1024) {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(1)}MB';
    }
    return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(2)}GB';
  }

  String _formatNumber(int number) {
    if (number < 1000) return number.toString();
    if (number < 1000000) return '${(number / 1000).toStringAsFixed(1)}k';
    return '${(number / 1000000).toStringAsFixed(1)}M';
  }

  @override
  Widget build(BuildContext context) {
    if (CredentialsService.credentials.isEmpty) {
      return const Scaffold(backgroundColor: AppColor.background, body: Center(child: CircularProgressIndicator()));
    }

    final userAsyncValue = ref.watch(userNotifierProvider);

    return userAsyncValue.when(
      loading: () {
        return const Scaffold(backgroundColor: AppColor.background, body: Center(child: CircularProgressIndicator()));
      },
      error: (error, stack) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_hasNavigated && mounted) {
            _hasNavigated = true;
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            );
          }
        });
        return const Scaffold();
      },
      data: (user) {
        if (!user.isExisting) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!_hasNavigated && mounted) {
              _hasNavigated = true;
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const SettingsScreen()),
              );
            }
          });
          return const Scaffold(backgroundColor: AppColor.background);
        }

        return Scaffold(
          backgroundColor: userAsyncValue.isLoading ? AppColor.background : AppColor.primary,
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isLandscape =
                    constraints.maxWidth > constraints.maxHeight;
                final horizontalPadding = isLandscape
                    ? constraints.maxWidth * 0.04
                    : 20.0;

                return SingleChildScrollView(
                  padding: EdgeInsets.symmetric(
                    horizontal: horizontalPadding,
                    vertical: isLandscape ? 16 : 24,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Header
                      _buildHeader(
                        user.plan ?? 'Free',
                        user.lastUpdated,
                        isLandscape,
                      ),
                      SizedBox(height: isLandscape ? 16 : 24),

                      // Credits Overview
                      _buildCreditsOverview(
                        creditsUsed: user.creditsUsage ?? 0,
                        creditsLimit: user.creditsLimit ?? 1,
                        percentage: (user.creditsUsedPercent ?? 0) / 100,
                        isLandscape: isLandscape,
                      ),
                      SizedBox(height: isLandscape ? 16 : 24),

                      // Usage Cards
                      if (isLandscape)
                        Row(
                          children: [
                            Expanded(
                              child: UsageIndicator(
                                icon: Icons.cloud_upload_outlined,
                                title: 'Storage',
                                usageText: _formatBytes(user.storageUsage ?? 0),
                                percentage:
                                    (user.storageCreditsUsage ?? 0) /
                                    (user.creditsLimit ?? 1).clamp(
                                      0.01,
                                      double.infinity,
                                    ),
                                isLandscape: true,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: UsageIndicator(
                                icon: Icons.swap_horiz,
                                title: 'Bandwidth',
                                usageText: _formatBytes(
                                  user.bandwidthUsage ?? 0,
                                ),
                                percentage:
                                    (user.bandwidthCreditsUsage ?? 0) /
                                    (user.creditsLimit ?? 1).clamp(
                                      0.01,
                                      double.infinity,
                                    ),
                                isLandscape: true,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            UsageIndicator(
                              icon: Icons.cloud_upload_outlined,
                              title: 'Storage',
                              usageText: _formatBytes(user.storageUsage ?? 0),
                              percentage:
                                  (user.storageCreditsUsage ?? 0) /
                                  (user.creditsLimit ?? 1).clamp(
                                    0.01,
                                    double.infinity,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            UsageIndicator(
                              icon: Icons.swap_horiz,
                              title: 'Bandwidth',
                              usageText: _formatBytes(user.bandwidthUsage ?? 0),
                              percentage:
                                  (user.bandwidthCreditsUsage ?? 0) /
                                  (user.creditsLimit ?? 1).clamp(
                                    0.01,
                                    double.infinity,
                                  ),
                            ),
                          ],
                        ),
                      SizedBox(height: isLandscape ? 16 : 24),

                      // Quick Stats
                      Text(
                        'Quick Stats',
                        style: TextStyle(
                          color: AppColor.white,
                          fontSize: isLandscape ? 16 : 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(height: isLandscape ? 12 : 16),
                      Row(
                        children: [
                          Expanded(
                            child: StatCard(
                              icon: Icons.image_outlined,
                              title: 'Resources',
                              value: _formatNumber(user.resources ?? 0),
                              iconBackgroundColor: AppColor.accentBlue,
                              isLandscape: isLandscape,
                            ),
                          ),
                          SizedBox(width: isLandscape ? 12 : 10),
                          Expanded(
                            child: StatCard(
                              icon: Icons.auto_awesome,
                              title: 'Derived',
                              value: _formatNumber(user.derivedResources ?? 0),
                              iconBackgroundColor: AppColor.secondaryBlue,
                              isLandscape: isLandscape,
                            ),
                          ),
                          SizedBox(width: isLandscape ? 12 : 10),
                          Expanded(
                            child: StatCard(
                              icon: Icons.trending_up,
                              title: 'Requests',
                              value: _formatNumber(user.requests ?? 0),
                              iconBackgroundColor: const Color(0xFF8B5CF6),
                              isLandscape: isLandscape,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          bottomNavigationBar: const CustomNavigator(),
        );
      },
    );
  }

  Widget _buildHeader(String plan, String? lastUpdated, bool isLandscape) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cloud Admin',
              style: TextStyle(
                color: AppColor.white,
                fontSize: isLandscape ? 22 : 26,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              lastUpdated != null ? 'Updated: $lastUpdated' : 'Welcome back',
              style: TextStyle(
                color: AppColor.white.withAlpha(150),
                fontSize: isLandscape ? 12 : 14,
              ),
            ),
          ],
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColor.accentBlue, AppColor.secondaryBlue],
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: AppColor.accentBlue.withAlpha(80),
                blurRadius: 12,
                spreadRadius: 1,
              ),
            ],
          ),
          child: Text(
            plan.toUpperCase(),
            style: TextStyle(
              color: AppColor.white,
              fontSize: isLandscape ? 11 : 12,
              fontWeight: FontWeight.bold,
              letterSpacing: 1.2,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildCreditsOverview({
    required double creditsUsed,
    required double creditsLimit,
    required double percentage,
    required bool isLandscape,
  }) {
    final safePercentage = percentage.clamp(0.0, 1.0);

    Color progressColor;
    if (safePercentage < 0.7) {
      progressColor = const Color(0xFF10B981);
    } else if (safePercentage < 0.9) {
      progressColor = const Color(0xFFF59E0B);
    } else {
      progressColor = const Color(0xFFEF4444);
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isLandscape ? 20 : 24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.darkGray, AppColor.darkGray.withAlpha(180)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColor.white.withAlpha(20), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withAlpha(60),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            'Credits Usage',
            style: TextStyle(
              color: AppColor.white.withAlpha(180),
              fontSize: isLandscape ? 14 : 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: isLandscape ? 16 : 24),
          SizedBox(
            width: isLandscape ? 100 : 140,
            height: isLandscape ? 100 : 140,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: isLandscape ? 100 : 140,
                  height: isLandscape ? 100 : 140,
                  child: CircularProgressIndicator(
                    value: safePercentage,
                    strokeWidth: isLandscape ? 10 : 14,
                    backgroundColor: AppColor.white.withAlpha(30),
                    valueColor: AlwaysStoppedAnimation<Color>(progressColor),
                    strokeCap: StrokeCap.round,
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(safePercentage * 100).toStringAsFixed(0)}%',
                      style: TextStyle(
                        color: AppColor.white,
                        fontSize: isLandscape ? 24 : 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'used',
                      style: TextStyle(
                        color: AppColor.white.withAlpha(150),
                        fontSize: isLandscape ? 11 : 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          SizedBox(height: isLandscape ? 16 : 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: AppColor.white.withAlpha(15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              '${creditsUsed.toStringAsFixed(2)} / ${creditsLimit.toStringAsFixed(2)} credits',
              style: TextStyle(
                color: AppColor.white.withAlpha(200),
                fontSize: isLandscape ? 13 : 15,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
