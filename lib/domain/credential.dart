class Credential {
  final String cloud;
  final String apiKey;
  final String apiSecret;

  const Credential({
    required this.cloud,
    required this.apiKey,
    required this.apiSecret,
  });

  bool get isEmpty => cloud.isEmpty || apiKey.isEmpty || apiSecret.isEmpty;
  bool get isValid => !isEmpty;

  static const empty = Credential(
    cloud: '',
    apiKey: '',
    apiSecret: '',
  );
}
