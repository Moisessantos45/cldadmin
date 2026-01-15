import 'dart:convert';
import 'package:cldadmin/config/utils/snackbar_helper.dart';
import 'package:cldadmin/domain/credential.dart';
import 'package:cldadmin/presentation/provider/resource_notifier.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cldadmin/domain/resource.dart';
import 'package:cldadmin/presentation/provider/credentials_provider.dart';

//NotifierProvider
final folderNotifierProvider =
    AsyncNotifierProvider<FolderNotifier, List<Resource>>(FolderNotifier.new);

//Notifier
class FolderNotifier extends AsyncNotifier<List<Resource>> {
  @override
  Future<List<Resource>> build() async {
    final creds = CredentialsService.credentials;
    debugPrint('FolderNotifier: Using credentials - cloud=${creds.cloud}');

    if (creds.isEmpty) {
      throw Exception('Cloudinary credentials not set');
    }

    return _loadFolders(creds, '');
  }

  Future<List<Resource>> _loadFolders(Credential creds, String path) async {
    try {
      final String pathSuffix = path.isEmpty ? '' : '/$path';
      final String url =
          'https://api.cloudinary.com/v1_1/${creds.cloud}/folders$pathSuffix';
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('${creds.apiKey}:${creds.apiSecret}'))}';

      final dio = Dio();
      final response = await dio.get(
        url,
        options: Options(
          responseType: ResponseType.json,
          headers: {'authorization': basicAuth},
        ),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to load folders: ${response.statusCode}');
      }

      final List<dynamic> foldersJson = response.data['folders'] ?? [];
      debugPrint('FolderNotifier: Folders JSON - $foldersJson');

      final List<Map<String, dynamic>> newFoldersJson = foldersJson
          .map((dynamic e) => e as Map<String, dynamic>)
          .toList();

      debugPrint('Loaded foldersJson folders from $url');

      return newFoldersJson.map(Resource.fromJson).toList();
    } catch (e, stackTrace) {
      debugPrint('FolderNotifier: Error loading folders - $e');
      state = AsyncValue.error(e, stackTrace);
      return [];
    }
  }

  Future<void> loadFolders(String path) async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() async {
      final creds = CredentialsService.credentials;
      if (creds.isEmpty) throw Exception('Credentials not set');

      return _loadFolders(creds, path);
    });
  }

  Future<void> uploadFolder(String path) async {
    try {
      if (path.isEmpty) {
        throw ArgumentError('Path cannot be empty');
      }

      final creds = CredentialsService.credentials;
      if (creds.isEmpty) {
        throw Exception('Cloudinary credentials not set');
      }

      final String url =
          'https://api.cloudinary.com/v1_1/${creds.cloud}/folders$path';
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('${creds.apiKey}:${creds.apiSecret}'))}';

      final dio = Dio();
      final response = await dio.post(
        url,
        options: Options(headers: {'authorization': basicAuth}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to upload folder: ${response.statusCode}');
      }

      state = state.whenData(
        (folders) => [...folders, Resource.fromJson(response.data)],
      );

      showGlobalSnackBar("Folder uploaded successfully");
    } on DioException catch (e) {
      showGlobalSnackBar("${e.message}", isError: true);
    } catch (e) {
      showGlobalSnackBar("Failed to upload folder", isError: true);
    }
  }

  Future<void> deleteFolder(String path) async {
    try {
      if (path.isEmpty) {
        throw ArgumentError('Path cannot be empty');
      }

      final creds = CredentialsService.credentials;
      if (creds.isEmpty) {
        throw Exception('Cloudinary credentials not set');
      }

      final resource = ref.read(resourceNotifierProvider.notifier);
      await resource.deleteResourcesByPrefix('$path/');

      final String url =
          'https://api.cloudinary.com/v1_1/${creds.cloud}/folders/$path';
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('${creds.apiKey}:${creds.apiSecret}'))}';

      final dio = Dio();
      final response = await dio.delete(
        url,
        options: Options(headers: {'authorization': basicAuth}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete folder: ${response.statusCode}');
      }

      state = state.whenData(
        (folders) => folders
            .where((folder) => folder.name != path.split('/').last)
            .toList(),
      );

      showGlobalSnackBar("Folder deleted successfully");
    } on DioException catch (e) {
      showGlobalSnackBar("${e.message}", isError: true);
    } catch (e) {
      showGlobalSnackBar("Failed to delete folder", isError: true);
    }
  }
}
