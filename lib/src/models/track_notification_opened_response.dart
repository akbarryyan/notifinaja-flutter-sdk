class TrackNotificationOpenedResponse {
  const TrackNotificationOpenedResponse({
    required this.logId,
    required this.notificationId,
    required this.deviceId,
    required this.openedAt,
    required this.alreadyTracked,
  });

  final String logId;
  final String notificationId;
  final String deviceId;
  final DateTime openedAt;
  final bool alreadyTracked;

  factory TrackNotificationOpenedResponse.fromJson(Map<String, dynamic> json) {
    final data = json["data"];

    if (data is! Map<String, dynamic>) {
      throw const FormatException(
          "Missing data payload in opened tracking response.");
    }

    return TrackNotificationOpenedResponse(
      logId: data["logId"] as String,
      notificationId: data["notificationId"] as String,
      deviceId: data["deviceId"] as String,
      openedAt: DateTime.parse(data["openedAt"] as String),
      alreadyTracked: data["alreadyTracked"] as bool? ?? false,
    );
  }
}
