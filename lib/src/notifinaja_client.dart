import "dart:convert";

import "package:http/http.dart" as http;

import "models/device_platform.dart";
import "models/notifinaja_config.dart";
import "models/register_device_response.dart";
import "models/track_notification_opened_response.dart";
import "notifinaja_exception.dart";

typedef FcmTokenProvider = Future<String?> Function();

class NotifinajaClient {
  NotifinajaClient(
    this.config, {
    http.Client? httpClient,
  }) : _httpClient = httpClient ?? http.Client();

  final NotifinajaConfig config;
  final http.Client _httpClient;
  String? _lastKnownFcmToken;

  Future<RegisterDeviceResponse> init({
    required FcmTokenProvider getFcmToken,
    required DevicePlatform platform,
    String? userIdentifier,
    String? appVersion,
    String? deviceModel,
  }) async {
    final token = await getFcmToken();

    if (token == null || token.trim().isEmpty) {
      throw const NotifinajaException(
        "FCM token is empty. Make sure notification permission and token retrieval succeeded.",
      );
    }

    _lastKnownFcmToken = token;

    return registerDevice(
      fcmToken: token,
      platform: platform,
      userIdentifier: userIdentifier,
      appVersion: appVersion,
      deviceModel: deviceModel,
    );
  }

  Future<RegisterDeviceResponse> registerDevice({
    required String fcmToken,
    required DevicePlatform platform,
    String? userIdentifier,
    String? appVersion,
    String? deviceModel,
  }) async {
    _lastKnownFcmToken = fcmToken;

    final response = await _httpClient.post(
      config.resolve("/api/devices/register"),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "apiKey": config.apiKey,
        "fcmToken": fcmToken,
        "platform": platform.value,
        if (userIdentifier != null) "userIdentifier": userIdentifier,
        if (appVersion != null) "appVersion": appVersion,
        if (deviceModel != null) "deviceModel": deviceModel,
      }),
    );

    final decoded = _decodeResponseBody(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NotifinajaException(
        decoded["error"] as String? ?? "Failed to register device.",
        statusCode: response.statusCode,
        details: decoded["details"],
      );
    }

    return RegisterDeviceResponse.fromJson(decoded);
  }

  Future<TrackNotificationOpenedResponse> trackNotificationOpened({
    required String notificationId,
    String? fcmToken,
    DateTime? openedAt,
  }) async {
    final resolvedFcmToken = fcmToken ?? _lastKnownFcmToken;

    if (resolvedFcmToken == null || resolvedFcmToken.trim().isEmpty) {
      throw const NotifinajaException(
        "FCM token is empty. Register the device first or pass fcmToken explicitly.",
      );
    }

    final response = await _httpClient.post(
      config.resolve("/api/notifications/opened"),
      headers: const {
        "Content-Type": "application/json",
        "Accept": "application/json",
      },
      body: jsonEncode({
        "notificationId": notificationId,
        "fcmToken": resolvedFcmToken,
        if (openedAt != null) "openedAt": openedAt.toUtc().toIso8601String(),
      }),
    );

    final decoded = _decodeResponseBody(response.body);

    if (response.statusCode < 200 || response.statusCode >= 300) {
      throw NotifinajaException(
        decoded["error"] as String? ?? "Failed to track opened notification.",
        statusCode: response.statusCode,
        details: decoded["details"],
      );
    }

    return TrackNotificationOpenedResponse.fromJson(decoded);
  }

  void dispose() {
    _httpClient.close();
  }

  Map<String, dynamic> _decodeResponseBody(String body) {
    final json = jsonDecode(body);

    if (json is! Map<String, dynamic>) {
      throw const NotifinajaException(
          "Unexpected response format from server.");
    }

    return json;
  }
}
