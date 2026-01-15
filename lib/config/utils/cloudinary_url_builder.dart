String buildCloudinaryUrl({
  required String originalUrl,
  String? format, // "png", "jpeg", "webp", "avif", "gif"
  int? quality, // 10-100 para q_<value>
  String? qualityAuto, // "low", "eco", "good", "best" para q_auto:<value>
  int? width, // w_<value>
  int? height, // h_<value>
  String? cropMode, // c_fill, c_fit, c_scale, etc.
  bool removeBackground = false, // e_background_removal
}) {
  // Separar la URL en partes
  // Ejemplo: https://res.cloudinary.com/demo/image/upload/v123/folder/image.jpg
  final regex = RegExp(
    r'(https://res\.cloudinary\.com/[^/]+/image/upload/)(.*)',
  );
  final match = regex.firstMatch(originalUrl);

  if (match == null) return originalUrl;

  final baseUrl = match.group(1)!;
  final rest = match.group(2)!;

  // Construir las transformaciones
  List<String> transformations = [];

  // Crop/resize mode
  if (cropMode != null && cropMode.isNotEmpty) {
    transformations.add('c_$cropMode');
  }

  // Width
  if (width != null && width > 0) {
    transformations.add('w_$width');
  }

  // Height
  if (height != null && height > 0) {
    transformations.add('h_$height');
  }

  // Quality (auto o específico)
  if (qualityAuto != null && qualityAuto.isNotEmpty) {
    transformations.add('q_auto:$qualityAuto');
  } else if (quality != null && quality > 0 && quality <= 100) {
    transformations.add('q_$quality');
  }

  // Remove background (requiere cuenta premium)
  if (removeBackground) {
    transformations.add('e_background_removal');
  }

  // Unir transformaciones con coma
  final transformString = transformations.join(',');

  // Construir URL final
  String finalUrl;
  if (transformString.isNotEmpty) {
    finalUrl = '$baseUrl$transformString/$rest';
  } else {
    finalUrl = originalUrl;
  }

  // Cambiar extensión si se especifica formato
  if (format != null && format.isNotEmpty) {
    final formatLower = format.toLowerCase();
    // Reemplazar la extensión actual
    finalUrl = finalUrl.replaceAll(
      RegExp(r'\.(jpg|jpeg|png|gif|webp|avif)$'),
      '.$formatLower',
    );
  }

  return finalUrl;
}
