import 'package:flutter/rendering.dart';

class Resource {
  final String name;
  final String path;
  final String externalId;
  final String format;
  double? width;
  double? height;

  Resource({
    required this.name,
    required this.path,
    required this.externalId,
    required this.format,
    this.width,
    this.height,
  });

  factory Resource.fromJson(Map<String, dynamic> json) {
    debugPrint('Resource JSON: $json');
    return Resource(
      name: json['name'] ?? Resource.nameFromPath(json['public_id']),
      path: json['path'] ?? json['public_id'],
      externalId: json['external_id'] ?? json['secure_url'],
      format: json['format'] ?? 'folder',
      width: double.tryParse(json['width']?.toString() ?? ''),
      height: double.tryParse(json['height']?.toString() ?? ''),
    );
  }

  static String nameFromPath(String? path) {
    if (path == null || path.isEmpty) {
      return '';
    }
    final segments = path.split('/');
    return segments.isNotEmpty ? segments.last : path;
  }
}
