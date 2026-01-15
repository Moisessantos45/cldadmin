import 'package:cldadmin/config/service/native_bridge.dart';
import 'package:cldadmin/domain/credential.dart';
import 'package:flutter/material.dart';

class CredentialsService {
  static Credential _credentials = Credential.empty;
  static bool _initialized = false;

  static Credential get credentials => _credentials;

  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    if (_initialized) {
      debugPrint('CredentialsService: Already initialized, skipping');
      return;
    }

    debugPrint('CredentialsService: Initializing...');
    final results = await Future.wait([
      NativeBridge.getKeyValue('cloud_name'),
      NativeBridge.getKeyValue('api_key'),
      NativeBridge.getKeyValue('api_secret'),
    ]);

    _credentials = Credential(
      cloud: results[0],
      apiKey: results[1],
      apiSecret: results[2],
    );
    _initialized = true;
    debugPrint('CredentialsService: Loaded - cloud=${_credentials.cloud}');
  }

  static Future<void> update({
    required String cloud,
    required String apiKey,
    required String apiSecret,
  }) async {
    await Future.wait([
      NativeBridge.saveKeyValue('cloud_name', cloud),
      NativeBridge.saveKeyValue('api_key', apiKey),
      NativeBridge.saveKeyValue('api_secret', apiSecret),
    ]);

    _credentials = Credential(
      cloud: cloud,
      apiKey: apiKey,
      apiSecret: apiSecret,
    );
    debugPrint('CredentialsService: Updated - cloud=$cloud');
  }
}
