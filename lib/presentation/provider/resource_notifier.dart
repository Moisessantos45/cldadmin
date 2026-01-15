import 'dart:convert';
import 'package:cldadmin/config/utils/snackbar_helper.dart';
import 'package:cldadmin/domain/resource.dart';
import 'package:cldadmin/domain/resource_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloudinary/cloudinary.dart';
import 'package:cldadmin/config/service/custom_content_image_provider.dart';
import 'package:cldadmin/config/service/native_bridge.dart';
import 'package:cldadmin/presentation/provider/credentials_provider.dart';

final resourceNotifierProvider =
    NotifierProvider<ResourceNotifier, ResourcePaginationState>(
      ResourceNotifier.new,
    );

class ResourceNotifier extends Notifier<ResourcePaginationState> {
  static const int _pageSize = 20;

  @override
  ResourcePaginationState build() {
    return ResourcePaginationState.empty;
  }

  Future<void> getResource(String path) async {
    state = ResourcePaginationState(
      currentPath: path,
      isLoadingMore: true,
      hasMore: true,
    );

    try {
      final result = await _fetchResources(path, null);
      final hasNext = result.nextCursor != null;
      debugPrint(
        'Initial load: got ${result.resources.length} items, hasNext: $hasNext, cursor: ${result.nextCursor}',
      );
      state = state.copyWith(
        resources: result.resources,
        nextCursor: result.nextCursor,
        clearCursor: !hasNext,
        hasMore: hasNext,
        isLoadingMore: false,
      );
    } catch (e) {
      debugPrint('ResourceNotifier: Error loading resources - $e');
      state = state.copyWith(
        isLoadingMore: false,
        hasMore: false,
        clearCursor: true,
      );
    }
  }

  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.nextCursor == null) {
      return;
    }

    state = state.copyWith(isLoadingMore: true);

    try {
      final result = await _fetchResources(state.currentPath, state.nextCursor);
      final hasNext = result.nextCursor != null;
      debugPrint(
        'Load more: got ${result.resources.length} items, hasNext: $hasNext, cursor: ${result.nextCursor}',
      );
      state = state.copyWith(
        resources: [...state.resources, ...result.resources],
        nextCursor: result.nextCursor,
        clearCursor: !hasNext,
        hasMore: hasNext,
        isLoadingMore: false,
      );
    } catch (e) {
      debugPrint('ResourceNotifier: Error loading more - $e');
      state = state.copyWith(isLoadingMore: false);
    }
  }

  Future<_FetchResult> _fetchResources(String path, String? cursor) async {
    final creds = CredentialsService.credentials;
    if (creds.isEmpty) {
      throw Exception('Cloudinary credentials not set');
    }

    final String folderPath = path.startsWith('/') ? path.substring(1) : path;
    final String prefix = folderPath.isEmpty ? '' : '$folderPath/';
    String url =
        'https://api.cloudinary.com/v1_1/${creds.cloud}/resources/image/upload?prefix=$prefix&max_results=$_pageSize';

    if (cursor != null) {
      url += '&next_cursor=$cursor';
    }

    debugPrint('Fetching resources from: $url');

    final String basicAuth =
        'Basic ${base64Encode(utf8.encode('${creds.apiKey}:${creds.apiSecret}'))}';

    final dio = Dio();
    final response = await dio.get(
      url,
      options: Options(headers: {'authorization': basicAuth}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load resources: ${response.statusCode}');
    }

    final List<dynamic> resourcesDynamic = response.data['resources'] ?? [];
    debugPrint('Fetched $resourcesDynamic resources');
    final String? nextCursor = response.data['next_cursor'];

    debugPrint(
      'Loaded ${resourcesDynamic.length} resources, nextCursor: $nextCursor',
    );

    final List<Map<String, dynamic>> resourcesJson = resourcesDynamic
        .map((dynamic e) => e as Map<String, dynamic>)
        .toList();

    return _FetchResult(
      resources: resourcesJson.map(Resource.fromJson).toList(),
      nextCursor: nextCursor,
    );
  }

  Future<void> uploadImage(String path) async {
    final String newPath = path.replaceFirst('/', '');
    final creds = CredentialsService.credentials;

    try {
      if (creds.isEmpty) {
        throw Exception('Cloudinary credentials not set');
      }

      final cloudinary = Cloudinary.signedConfig(
        apiKey: creds.apiKey,
        apiSecret: creds.apiSecret,
        cloudName: creds.cloud,
      );

      List<String> selectedImageFiles = await NativeBridge.pickMultipleImages();

      for (var item in selectedImageFiles) {
        final batchBytes = await ContentUriImageProvider.loadThumbnailsBatch(
          uris: [item],
          maxSize: 200,
          quality: 75,
        );

        final CloudinaryResponse response = await cloudinary.upload(
          fileBytes: batchBytes.first,
          folder: newPath,
          progressCallback: (count, total) {
            debugPrint('Uploading image with progress: $count/$total');
          },
        );

        if (response.secureUrl == null) {
          throw Exception('Failed to upload image');
        }

        final newResource = Resource(
          name: Resource.nameFromPath(response.publicId),
          path: response.publicId ?? '',
          externalId: response.secureUrl ?? '',
          format: response.format ?? '',
        );

        state = state.copyWith(resources: [newResource, ...state.resources]);
      }

      showGlobalSnackBar("Images uploaded successfully");
    } catch (e) {
      showGlobalSnackBar("Failed to upload images", isError: true);
    }
  }

  Future<void> deleteImage(String publicId) async {
    final creds = CredentialsService.credentials;

    try {
      if (creds.isEmpty) {
        throw Exception('Cloudinary credentials not set');
      }

      final cloudinary = Cloudinary.signedConfig(
        apiKey: creds.apiKey,
        apiSecret: creds.apiSecret,
        cloudName: creds.cloud,
      );

      final response = await cloudinary.destroy(
        publicId,
        resourceType: CloudinaryResourceType.image,
        invalidate: false,
      );

      if (!response.isSuccessful) {
        throw Exception('Failed to delete image');
      }

      state = state.copyWith(
        resources: state.resources
            .where((resource) => resource.path != publicId)
            .toList(),
      );

      showGlobalSnackBar("Image deleted successfully");
    } catch (e) {
      showGlobalSnackBar("Failed to delete image", isError: true);
    }
  }

  //     curl \
  // -d "prefix=products/shoes/" \
  // -X DELETE \
  // "https://<API_KEY>:<API_SECRET>@api.cloudinary.com/v1_1/<cloud_name>/resources/image/upload"
  Future<void> deleteResourcesByPrefix(String prefix) async {
    try {
      final creds = CredentialsService.credentials;
      if (creds.isEmpty) {
        throw Exception('Cloudinary credentials not set');
      }

      final String url =
          'https://api.cloudinary.com/v1_1/${creds.cloud}/resources/image/upload?prefix=$prefix';
      final String basicAuth =
          'Basic ${base64Encode(utf8.encode('${creds.apiKey}:${creds.apiSecret}'))}';

      final dio = Dio();
      final response = await dio.delete(
        url,
        options: Options(headers: {'authorization': basicAuth}),
      );

      if (response.statusCode != 200) {
        throw Exception('Failed to delete resources: ${response.statusCode}');
      }

      state = state.copyWith(
        resources: state.resources
            .where((resource) => !resource.path.startsWith(prefix))
            .toList(),
      );

      showGlobalSnackBar("Resources deleted successfully");
    } catch (e) {
      rethrow;
    }
  }

}

class _FetchResult {
  final List<Resource> resources;
  final String? nextCursor;

  _FetchResult({required this.resources, this.nextCursor});
}
