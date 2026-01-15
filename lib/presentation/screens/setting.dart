import 'package:cldadmin/config/app_color.dart';
import 'package:cldadmin/config/utils/snackbar_helper.dart';
import 'package:cldadmin/presentation/provider/credentials_provider.dart';
import 'package:cldadmin/presentation/provider/user_notifier.dart';
import 'package:cldadmin/presentation/screens/about.dart';
import 'package:cldadmin/presentation/screens/home.dart';
import 'package:cldadmin/presentation/widgets/custom_input.dart';
import 'package:cldadmin/presentation/widgets/navigator.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final GlobalKey<ScaffoldState> scaffoldKey = GlobalKey<ScaffoldState>();
  TextEditingController cloudNameController = TextEditingController();
  TextEditingController usernameController = TextEditingController();
  TextEditingController passwordController = TextEditingController();
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final creds = CredentialsService.credentials;
    cloudNameController.text = creds.cloud;
    usernameController.text = creds.apiKey;
    passwordController.text = creds.apiSecret;
  }

  Future<void> saveKeys() async {
    if (_isSaving) return;

    if (cloudNameController.text.trim().isEmpty ||
        usernameController.text.trim().isEmpty ||
        passwordController.text.trim().isEmpty) {
      showGlobalSnackBar("Please fill all fields", isError: true);
      return;
    }

    setState(() => _isSaving = true);

    try {
      await CredentialsService.update(
        cloud: cloudNameController.text.trim(),
        apiKey: usernameController.text.trim(),
        apiSecret: passwordController.text.trim(),
      );

      ref.invalidate(userNotifierProvider);

      showGlobalSnackBar("Credentials saved successfully");
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const HomeScreen()),
        );
      }
    } catch (e) {
      showGlobalSnackBar("Error saving credentials: $e", isError: true);
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColor.darkGray,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Text('Logout', style: TextStyle(color: AppColor.white)),
        content: const Text(
          'Are you sure you want to clear your credentials?',
          style: TextStyle(color: Colors.white70),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(
              'Cancel',
              style: TextStyle(color: AppColor.white.withAlpha(180)),
            ),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Logout',
              style: TextStyle(color: Color(0xFFEF4444)),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await CredentialsService.update(cloud: '', apiKey: '', apiSecret: '');
      ref.invalidate(userNotifierProvider);

      if (mounted) {
        setState(() {
          cloudNameController.clear();
          usernameController.clear();
          passwordController.clear();
        });
        showGlobalSnackBar("Credentials cleared");
      }
    }
  }

  @override
  void dispose() {
    cloudNameController.dispose();
    usernameController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final creds = CredentialsService.credentials;
    final hasCredentials = !creds.isEmpty;

    return Scaffold(
      backgroundColor: AppColor.primary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth > constraints.maxHeight;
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
                  _buildHeader(isLandscape),
                  SizedBox(height: isLandscape ? 20 : 28),

                  // User Card (if has credentials)
                  if (hasCredentials) ...[
                    _buildUserCard(creds.cloud, isLandscape),
                    SizedBox(height: isLandscape ? 20 : 28),
                  ],

                  // Cloud Connection Section
                  _buildSectionTitle(
                    icon: Icons.cloud_outlined,
                    title: 'Cloud Connection',
                    isLandscape: isLandscape,
                  ),
                  SizedBox(height: isLandscape ? 12 : 16),
                  CustomInputField(
                    controller: cloudNameController,
                    isLandscape: isLandscape,
                    hintText: "Cloud Name",
                    isPasswordField: false,
                    iconData: Icons.person_outline,
                  ),
                  SizedBox(height: isLandscape ? 20 : 28),

                  // Security Credentials Section
                  _buildSectionTitle(
                    icon: Icons.security_outlined,
                    title: 'Security Credentials',
                    isLandscape: isLandscape,
                  ),
                  SizedBox(height: isLandscape ? 12 : 16),
                  CustomInputField(
                    controller: usernameController,
                    isLandscape: isLandscape,
                    hintText: "API Key",
                    isPasswordField: false,
                    iconData: Icons.vpn_key_outlined,
                  ),
                  SizedBox(height: isLandscape ? 10 : 14),
                  CustomInputField(
                    controller: passwordController,
                    isLandscape: isLandscape,
                    hintText: "API Secret",
                    isPasswordField: true,
                    iconData: Icons.lock_outline,
                  ),
                  SizedBox(height: isLandscape ? 24 : 32),

                  // About Section
                  _buildSectionTitle(
                    icon: Icons.info_outline,
                    title: 'About',
                    isLandscape: isLandscape,
                  ),
                  SizedBox(height: isLandscape ? 12 : 16),
                  _buildAboutButton(isLandscape),
                  SizedBox(height: isLandscape ? 24 : 32),

                  // Save Button
                  _buildSaveButton(isLandscape),
                ],
              ),
            );
          },
        ),
      ),
      bottomNavigationBar: const CustomNavigator(),
    );
  }

  Widget _buildHeader(bool isLandscape) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Settings',
              style: TextStyle(
                color: AppColor.white,
                fontSize: isLandscape ? 22 : 26,
                fontWeight: FontWeight.bold,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Manage your Cloudinary credentials',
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
            Icons.settings_outlined,
            color: AppColor.white.withAlpha(200),
            size: isLandscape ? 22 : 26,
          ),
        ),
      ],
    );
  }

  Widget _buildUserCard(String cloudName, bool isLandscape) {
    return Container(
      padding: EdgeInsets.all(isLandscape ? 14 : 18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.darkGray, AppColor.darkGray.withAlpha(180)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.white.withAlpha(20), width: 1),
        boxShadow: [
          BoxShadow(
            color: AppColor.black.withAlpha(40),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(isLandscape ? 10 : 12),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColor.accentBlue, AppColor.secondaryBlue],
              ),
              borderRadius: BorderRadius.circular(12),
              boxShadow: [
                BoxShadow(
                  color: AppColor.accentBlue.withAlpha(60),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              Icons.cloud,
              color: AppColor.white,
              size: isLandscape ? 24 : 28,
            ),
          ),
          SizedBox(width: isLandscape ? 12 : 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  cloudName,
                  style: TextStyle(
                    color: AppColor.white,
                    fontWeight: FontWeight.bold,
                    fontSize: isLandscape ? 14 : 16,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF10B981),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      'Connected',
                      style: TextStyle(
                        color: AppColor.white.withAlpha(180),
                        fontSize: isLandscape ? 11 : 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: _handleLogout,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: EdgeInsets.all(isLandscape ? 8 : 10),
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withAlpha(20),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.logout,
                  color: const Color(0xFFEF4444),
                  size: isLandscape ? 20 : 22,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle({
    required IconData icon,
    required String title,
    required bool isLandscape,
  }) {
    return Row(
      children: [
        Icon(icon, color: AppColor.accentBlue, size: isLandscape ? 18 : 22),
        const SizedBox(width: 10),
        Text(
          title,
          style: TextStyle(
            color: AppColor.white,
            fontWeight: FontWeight.bold,
            fontSize: isLandscape ? 16 : 18,
          ),
        ),
      ],
    );
  }

  Widget _buildSaveButton(bool isLandscape) {
    return SizedBox(
      width: double.infinity,
      height: isLandscape ? 44 : 52,
      child: Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColor.accentBlue, AppColor.secondaryBlue],
          ),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: AppColor.accentBlue.withAlpha(60),
              blurRadius: 16,
              spreadRadius: 1,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: ElevatedButton(
          onPressed: _isSaving ? null : saveKeys,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.transparent,
            shadowColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
          ),
          child: _isSaving
              ? SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      AppColor.white,
                    ),
                  ),
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.save_outlined,
                      color: AppColor.white,
                      size: isLandscape ? 18 : 20,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      "Save Settings",
                      style: TextStyle(
                        color: AppColor.white,
                        fontSize: isLandscape ? 14 : 16,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _buildAboutButton(bool isLandscape) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AboutScreen()),
          );
        },
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: EdgeInsets.all(isLandscape ? 14 : 16),
          decoration: BoxDecoration(
            color: AppColor.darkGray.withAlpha(120),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColor.white.withAlpha(15), width: 1),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      AppColor.accentBlue.withAlpha(80),
                      AppColor.secondaryBlue.withAlpha(80),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.info_outline,
                  color: AppColor.accentBlue,
                  size: isLandscape ? 18 : 20,
                ),
              ),
              SizedBox(width: isLandscape ? 12 : 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'About CldAdmin',
                      style: TextStyle(
                        color: AppColor.white,
                        fontSize: isLandscape ? 14 : 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Version, developer info & more',
                      style: TextStyle(
                        color: AppColor.white.withAlpha(150),
                        fontSize: isLandscape ? 11 : 12,
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios,
                color: AppColor.white.withAlpha(100),
                size: 16,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
