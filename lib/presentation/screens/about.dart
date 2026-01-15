import 'dart:io';
import 'package:cldadmin/config/utils/snackbar_helper.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cldadmin/config/config.dart';
import 'package:cldadmin/config/service/native_bridge.dart';
import 'package:cldadmin/config/app_color.dart';

class AboutScreen extends StatefulWidget {
  const AboutScreen({super.key});

  @override
  State<AboutScreen> createState() => _AboutScreenState();
}

class _AboutScreenState extends State<AboutScreen> {
  final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  static const String _appName = 'CldAdmin';
  static const String _framework = 'Flutter 3.8.1';
  static const String _developer = 'Moises Santos';
  static const String _contactEmail = 'moisessantoshdz45@gmail.com';
  static const String _website = 'mmabitec.me';
  static const String _description =
      'Una aplicación para administrar tu cuenta de Cloudinary de forma más sencilla y fácil. '
      'Permite subir, eliminar archivos, realizar transformaciones, visualizar recursos y mucho más.';

  bool downloading = false;

  String versionCode = "1.0.0";

  DateTime currentDate = DateTime.now();

  Future<void> _initializeVersion() async {
    debugPrint("Obteniendo versión de la aplicación... ${Config.API_URL}");
    if (Config.API_URL.isEmpty) {
      debugPrint("ERROR: API_URL vacío, abortando...");
      return;
    }

    final version = await NativeBridge.getAppVersion();
    debugPrint("Version: $version");
    if (version == null) return;
    setState(() {
      versionCode = version['version'] ?? versionCode;
    });
  }

  Future<void> downloadAPK() async {
    setState(() => downloading = true);
    try {
      final dio = Dio();
      final response = await dio.post(
        Config.API_URL,
        queryParameters: {'app': 'cldadmin-$versionCode'},
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode != 200) {
        throw Exception("Error al descargar el APK");
      }

      final appName =
          response.headers.value('x-app-name') ?? 'cldadmin-$versionCode.apk';

      final directory = await getExternalStorageDirectory();
      final filePath = '${directory?.path}/$appName';
      final file = File(filePath);

      await file.writeAsBytes(response.data);
      debugPrint("APK descargado correctamente");
      await _installAPK(appName);
    } catch (e) {
      debugPrint("Error al descargar el APK");
    } finally {
      setState(() => downloading = false);
    }
  }

  Future<void> _installAPK(String pathFile) async {
    final directory = await getExternalStorageDirectory();
    final filePath = '${directory?.path}/$pathFile';

    NativeBridge.installApk(filePath)
        .then((_) {
          debugPrint("Instalación iniciada");
        })
        .catchError((error) {
          debugPrint("Error al iniciar la instalación");
        })
        .whenComplete(() {
          setState(() => downloading = false);
        });
  }

  Future<void> checkVersion(String versionCode) async {
    setState(() {
      downloading = true;
    });

    try {
      final dio = Dio();

      final response = await dio.get(
        '${Config.API_URL}/version-check',
        queryParameters: {'app': 'zylix-$versionCode'},
      );

      if (response.statusCode == 200) {
        final data = response.data;
        debugPrint("Version: $data");
        if (data['data'] != null && data['data']['codeVersion'] != null) {
          if (data['data']['codeVersion'] != versionCode) {
            showGlobalSnackBar("Nueva versión disponible. Descargando...");
            await downloadAPK();
          }
        } else {
          showGlobalSnackBar("Ya tienes la última versión");
        }
      }
      debugPrint('Versión verificada correctamente');
    } on DioException catch (e) {
      if (e.response?.statusCode == 500) {
        debugPrint(
          'Servidor API caído (${e.response?.statusCode}), usando versión local',
        );
      } else {
        rethrow;
      }
    } catch (e) {
      debugPrint('Error al verificar la versión: $e');
      showGlobalSnackBar("Error al verificar actualizaciones", isError: true);
    } finally {
      if (mounted) {
        setState(() {
          downloading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      _initializeVersion();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColor.primary,
      appBar: AppBar(
        backgroundColor: AppColor.primary,
        title: const Text('Acerca de'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColor.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final isLandscape = constraints.maxWidth > constraints.maxHeight;
            final horizontalPadding = isLandscape
                ? constraints.maxWidth * 0.1
                : 24.0;
            final maxContentWidth = isLandscape ? 600.0 : double.infinity;

            return SingleChildScrollView(
              padding: EdgeInsets.symmetric(
                horizontal: horizontalPadding,
                vertical: isLandscape ? 16 : 24,
              ),
              child: Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: maxContentWidth),
                  child: Column(
                    children: [
                      // Logo & App Name
                      _buildLogoSection(isLandscape),
                      SizedBox(height: isLandscape ? 20 : 32),

                      // Description Card
                      _buildDescriptionCard(isLandscape),
                      SizedBox(height: isLandscape ? 16 : 24),

                      // Info Cards Grid
                      if (isLandscape)
                        Row(
                          children: [
                            Expanded(
                              child: _buildInfoCard(
                                icon: Icons.code,
                                title: 'Versión',
                                value: versionCode,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildInfoCard(
                                icon: Icons.flutter_dash,
                                title: 'Framework',
                                value: _framework,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildInfoCard(
                              icon: Icons.code,
                              title: 'Versión',
                              value: versionCode,
                            ),
                            const SizedBox(height: 12),
                            _buildInfoCard(
                              icon: Icons.flutter_dash,
                              title: 'Framework',
                              value: _framework,
                            ),
                          ],
                        ),
                      SizedBox(height: isLandscape ? 16 : 24),

                      // Developer Section
                      _buildSectionTitle('Desarrollador', isLandscape),
                      const SizedBox(height: 12),
                      _buildContactCard(
                        icon: Icons.person,
                        title: 'Desarrollador',
                        value: _developer,
                        isLandscape: isLandscape,
                      ),
                      const SizedBox(height: 12),
                      _buildContactCard(
                        icon: Icons.email,
                        title: 'Contacto',
                        value: _contactEmail,
                        onTap: () {},
                        isLandscape: isLandscape,
                      ),
                      const SizedBox(height: 12),
                      _buildContactCard(
                        icon: Icons.language,
                        title: 'Sitio Web',
                        value: _website,
                        onTap: () {},
                        isLandscape: isLandscape,
                      ),
                      SizedBox(height: isLandscape ? 24 : 32),
                      _buildUpdateButton(context, isLandscape),
                      SizedBox(height: isLandscape ? 16 : 24),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildLogoSection(bool isLandscape) {
    return Column(
      children: [
        Container(
          width: isLandscape ? 80 : 100,
          height: isLandscape ? 80 : 100,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColor.accentBlue.withAlpha(60),
                blurRadius: 24,
                spreadRadius: 2,
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset(
              'assets/logo/logo.jpg',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) => Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColor.accentBlue, AppColor.secondaryBlue],
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Icon(
                  Icons.cloud,
                  size: isLandscape ? 40 : 50,
                  color: AppColor.white,
                ),
              ),
            ),
          ),
        ),
        SizedBox(height: isLandscape ? 12 : 16),
        Text(
          _appName,
          style: TextStyle(
            color: AppColor.white,
            fontSize: isLandscape ? 24 : 28,
            fontWeight: FontWeight.bold,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColor.accentBlue, AppColor.secondaryBlue],
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            'v$versionCode',
            style: TextStyle(
              color: AppColor.white,
              fontSize: isLandscape ? 11 : 12,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDescriptionCard(bool isLandscape) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isLandscape ? 16 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [AppColor.darkGray, AppColor.darkGray.withAlpha(180)],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColor.white.withAlpha(20), width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColor.accentBlue.withAlpha(40),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.info_outline,
                  color: AppColor.accentBlue,
                  size: isLandscape ? 18 : 20,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'Descripción',
                style: TextStyle(
                  color: AppColor.white,
                  fontSize: isLandscape ? 14 : 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          SizedBox(height: isLandscape ? 12 : 16),
          Text(
            _description,
            style: TextStyle(
              color: AppColor.white.withAlpha(200),
              fontSize: isLandscape ? 13 : 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColor.darkGray.withAlpha(150),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColor.white.withAlpha(15), width: 1),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColor.secondaryBlue.withAlpha(50),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: AppColor.accentBlue, size: 20),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: AppColor.white.withAlpha(150),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  color: AppColor.white,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isLandscape) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        title,
        style: TextStyle(
          color: AppColor.white,
          fontSize: isLandscape ? 16 : 18,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildContactCard({
    required IconData icon,
    required String title,
    required String value,
    VoidCallback? onTap,
    required bool isLandscape,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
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
                child: Icon(icon, color: AppColor.accentBlue, size: 20),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: AppColor.white.withAlpha(150),
                        fontSize: isLandscape ? 11 : 12,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyle(
                        color: AppColor.white,
                        fontSize: isLandscape ? 13 : 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
              if (onTap != null)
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

  Widget _buildUpdateButton(BuildContext context, bool isLandscape) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: downloading ? null : () => checkVersion(versionCode),
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColor.accentBlue,
          foregroundColor: AppColor.white,
          padding: EdgeInsets.symmetric(vertical: isLandscape ? 14 : 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          elevation: 4,
          shadowColor: AppColor.accentBlue.withAlpha(100),
        ),
        icon: const Icon(Icons.update, size: 22),
        label: Text(
          'Buscar Actualizaciones',
          style: TextStyle(
            fontSize: isLandscape ? 14 : 16,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }
}
