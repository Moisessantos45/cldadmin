import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class NativeBridge {
  static const MethodChannel _channel = MethodChannel(
    'com.example.cldadmin/channel',
  );

  static Future<Uint8List> getBytesFromUri(String uriString) async {
    try {
      final result = await _channel.invokeMethod('getBytesFromUri', {
        'uri': uriString,
      });
      return result as Uint8List;
    } catch (e) {
      throw Exception('Error leyendo URI: $e');
    }
  }

  static Future<List<String>> pickMultipleImages() async {
    try {
      final List<dynamic>? result = await _channel.invokeMethod(
        'pickMultipleImages',
      );
      return result?.cast<String>() ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<List<String>> pickMultiplePDFs() async {
    try {
      final List<dynamic>? result = await _channel.invokeMethod(
        'pickMultiplePDFs',
      );
      return result?.cast<String>() ?? [];
    } catch (e) {
      return [];
    }
  }

  static Future<bool> setExecutable(String path) async {
    return await _channel.invokeMethod('setExecutable', {'path': path}) ??
        false;
  }

  static Future<String?> pickFolder() async {
    try {
      final String? result = await _channel.invokeMethod('pickFolder');
      return result;
    } catch (e) {
      return null;
    }
  }

  static Future<void> installApk(String filePath) async {
    await _channel.invokeMethod('installApk', {'filePath': filePath});
  }

  static Future<Map<String, dynamic>?> getAppVersion() async {
    try {
      final result = await _channel.invokeMethod('get-app-version');

      if (result != null && result is Map) {
        return Map<String, dynamic>.from(result);
      }

      return null;
    } on PlatformException catch (_) {
      return null;
    }
  }

  static Future<void> restartApp() async {
    try {
      await _channel.invokeMethod("restart_app");
    } catch (e) {
      debugPrint("Error restarting app: $e");
    }
  }

  static Future<String> getKeyValue(String key) async {
    try {
      final result = await _channel.invokeMethod('get-key-value', {'key': key});
      return result ?? "";
    } catch (e) {
      debugPrint("Error getting key-value: $e");
      return "";
    }
  }

  static Future<bool> saveKeyValue(String key, String value) async {
    try {
      await _channel.invokeMethod('save-key-value', {
        'key': key,
        'value': value,
      });
      return true;
    } catch (e) {
      debugPrint("Error saving key-value-int: $e");
      return false;
    }
  }

  static Future<void> showNotification(
    String title,
    String message,
    String channelId,
  ) async {
    try {
      await _channel.invokeMethod('showNotification', {
        'title': title,
        'message': message,
        'channelId': channelId,
      });
    } catch (e) {
      debugPrint("Error showing notification: $e");
    }
  }

  static Future<List<String>> getFileNamesBatch(List<String> listPaths) async {
    try {
      final List<dynamic> response = await _channel.invokeMethod(
        "getFileNamesBatch",
        {"uris": listPaths},
      );

      return List<String>.from(response);
    } catch (e) {
      debugPrint("Error $e");
      return [];
    }
  }
}
