import 'dart:convert';
import 'package:cldadmin/domain/credential.dart';
import 'package:cldadmin/domain/user.dart';
import 'package:cldadmin/presentation/provider/credentials_provider.dart';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final userNotifierProvider = AsyncNotifierProvider<UserNotifier, User>(
  UserNotifier.new,
);

class UserNotifier extends AsyncNotifier<User> {
  @override
  Future<User> build() async {
    final creds = CredentialsService.credentials;
    debugPrint('UserNotifier: Using credentials - cloud=${creds.cloud}');

    if (creds.isEmpty) {
      throw Exception('Cloudinary credentials not set or empty');
    }

    return await _fetchUser(creds);
  }

  Future<User> _fetchUser(Credential creds) async {
    final String url = 'https://api.cloudinary.com/v1_1/${creds.cloud}/usage';
    final String basicAuth =
        'Basic ${base64Encode(utf8.encode('${creds.apiKey}:${creds.apiSecret}'))}';

    debugPrint('UserNotifier: Fetching user from API...');
    final dio = Dio();

    final response = await dio.get(
      url,
      options: Options(headers: {'authorization': basicAuth}),
    );

    if (response.statusCode != 200) {
      throw Exception('Failed to load user: ${response.statusCode}');
    }

    debugPrint(
      'UserNotifier: User data fetched successfully. ${response.data.toString()}',
    );

    // response.data ya es un Map (Dio lo parsea automáticamente)
    final Map<String, dynamic> responseBody = response.data;
    return User.fromJson(responseBody);
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
  }
}
