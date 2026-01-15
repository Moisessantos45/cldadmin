class User {
  String? plan;
  String? lastUpdated;
  String? dateRequested;
  int? objectsUsage;
  int? bandwidthUsage;
  double? bandwidthCreditsUsage;
  int? storageUsage;
  double? storageCreditsUsage;
  double? creditsUsage;
  double? creditsLimit;
  double? creditsUsedPercent;
  int? resources;
  int? derivedResources;
  int? requests;
  bool isExisting;

  User({
    this.plan,
    this.lastUpdated,
    this.dateRequested,
    this.objectsUsage,
    this.bandwidthUsage,
    this.bandwidthCreditsUsage,
    this.storageUsage,
    this.storageCreditsUsage,
    this.creditsUsage,
    this.creditsLimit,
    this.creditsUsedPercent,
    this.resources,
    this.derivedResources,
    this.requests,
    this.isExisting = false,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      plan: json['plan'] ?? '',
      lastUpdated: json['last_updated'] ?? '',
      dateRequested: json['date_requested'] ?? '',
      objectsUsage: int.tryParse(json['objects']['usage'].toString()) ?? 0,
      bandwidthUsage: int.tryParse(json['bandwidth']['usage'].toString()) ?? 0,
      bandwidthCreditsUsage:
          double.tryParse(json['bandwidth']['credits_usage'].toString()) ?? 0.0,
      storageUsage: int.tryParse(json['storage']['usage'].toString()) ?? 0,
      storageCreditsUsage:
          double.tryParse(json['storage']['credits_usage'].toString()) ?? 0.0,
      creditsUsage: double.tryParse(json['credits']['usage'].toString()) ?? 0.0,
      creditsLimit: double.tryParse(json['credits']['limit'].toString()) ?? 0.0,
      creditsUsedPercent:
          double.tryParse(json['credits']['used_percent'].toString()) ?? 0.0,
      resources: int.tryParse(json['resources'].toString()) ?? 0,
      derivedResources: int.tryParse(json['derived_resources'].toString()) ?? 0,
      requests: int.tryParse(json['requests'].toString()) ?? 0,
      isExisting: true,
    );
  }

  factory User.empty() {
    return User(
      plan: null,
      lastUpdated: null,
      dateRequested: null,
      objectsUsage: 0,
      bandwidthUsage: 0,
      bandwidthCreditsUsage: 0.0,
      storageUsage: 0,
      storageCreditsUsage: 0.0,
      creditsUsage: 0.0,
      creditsLimit: 0.0,
      creditsUsedPercent: 0.0,
      resources: 0,
      derivedResources: 0,
      requests: 0,
      isExisting: false,
    );
  }
}
