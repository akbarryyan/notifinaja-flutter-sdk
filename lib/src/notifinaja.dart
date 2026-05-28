import "models/device_platform.dart";
import "models/notifinaja_config.dart";
import "models/register_device_response.dart";
import "models/track_notification_opened_response.dart";
import "notifinaja_client.dart";
import "notifinaja_exception.dart";

class Notifinaja {
  Notifinaja._();

  static NotifinajaClient? _client;

  static NotifinajaClient get client {
    final instance = _client;

    if (instance == null) {
      throw const NotifinajaException(
        "Notifinaja has not been initialized. Call Notifinaja.init(...) first.",
      );
    }

    return instance;
  }

  static Future<RegisterDeviceResponse> init({
    required String apiKey,
    required String baseUrl,
    required FcmTokenProvider getFcmToken,
    required DevicePlatform platform,
    String? userId,
    String? appVersion,
    String? deviceModel,
  }) async {
    final instance = NotifinajaClient(
      NotifinajaConfig(
        apiKey: apiKey,
        baseUrl: baseUrl,
      ),
    );

    _client = instance;

    return instance.init(
      getFcmToken: getFcmToken,
      platform: platform,
      userIdentifier: userId,
      appVersion: appVersion,
      deviceModel: deviceModel,
    );
  }

  static Future<RegisterDeviceResponse> registerDevice({
    required String fcmToken,
    required DevicePlatform platform,
    String? userId,
    String? appVersion,
    String? deviceModel,
  }) {
    return client.registerDevice(
      fcmToken: fcmToken,
      platform: platform,
      userIdentifier: userId,
      appVersion: appVersion,
      deviceModel: deviceModel,
    );
  }

  static Future<TrackNotificationOpenedResponse> trackNotificationOpened({
    required String notificationId,
    String? fcmToken,
    String? apiKey,
    String? baseUrl,
    DateTime? openedAt,
  }) {
    final instance =
        _client ?? _createFallbackClient(apiKey: apiKey, baseUrl: baseUrl);

    return instance.trackNotificationOpened(
      notificationId: notificationId,
      fcmToken: fcmToken,
      openedAt: openedAt,
    );
  }

  static NotifinajaClient _createFallbackClient({
    String? apiKey,
    String? baseUrl,
  }) {
    if (apiKey == null ||
        apiKey.trim().isEmpty ||
        baseUrl == null ||
        baseUrl.trim().isEmpty) {
      throw const NotifinajaException(
        "Notifinaja client is not initialized. Provide apiKey and baseUrl or call Notifinaja.init(...) first.",
      );
    }

    final instance = NotifinajaClient(
      NotifinajaConfig(
        apiKey: apiKey,
        baseUrl: baseUrl,
      ),
    );

    _client = instance;
    return instance;
  }

  static void reset() {
    _client?.dispose();
    _client = null;
  }
}
