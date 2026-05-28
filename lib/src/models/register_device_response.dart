class RegisterDeviceResponse {
  const RegisterDeviceResponse({
    required this.message,
    required this.project,
    required this.device,
  });

  final String message;
  final RegisteredProject project;
  final RegisteredDevice device;

  factory RegisterDeviceResponse.fromJson(Map<String, dynamic> json) {
    final data = json["data"] as Map<String, dynamic>;

    return RegisterDeviceResponse(
      message: json["message"] as String? ?? "Device registered successfully.",
      project: RegisteredProject.fromJson(
        data["project"] as Map<String, dynamic>,
      ),
      device: RegisteredDevice.fromJson(
        data["device"] as Map<String, dynamic>,
      ),
    );
  }
}

class RegisteredProject {
  const RegisteredProject({
    required this.id,
    required this.name,
    required this.apiKey,
  });

  final String id;
  final String name;
  final String apiKey;

  factory RegisteredProject.fromJson(Map<String, dynamic> json) {
    return RegisteredProject(
      id: json["id"] as String,
      name: json["name"] as String,
      apiKey: json["apiKey"] as String,
    );
  }
}

class RegisteredDevice {
  const RegisteredDevice({
    required this.id,
    required this.projectId,
    required this.fcmToken,
    required this.platform,
    this.userIdentifier,
    this.appVersion,
    this.deviceModel,
    this.lastActiveAt,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String projectId;
  final String fcmToken;
  final String platform;
  final String? userIdentifier;
  final String? appVersion;
  final String? deviceModel;
  final DateTime? lastActiveAt;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory RegisteredDevice.fromJson(Map<String, dynamic> json) {
    return RegisteredDevice(
      id: json["id"] as String,
      projectId: json["projectId"] as String,
      fcmToken: json["fcmToken"] as String,
      platform: json["platform"] as String,
      userIdentifier: json["userIdentifier"] as String?,
      appVersion: json["appVersion"] as String?,
      deviceModel: json["deviceModel"] as String?,
      lastActiveAt: _parseDateTime(json["lastActiveAt"]),
      createdAt: _parseDateTime(json["createdAt"]),
      updatedAt: _parseDateTime(json["updatedAt"]),
    );
  }

  static DateTime? _parseDateTime(Object? value) {
    if (value is! String || value.isEmpty) {
      return null;
    }

    return DateTime.tryParse(value);
  }
}
