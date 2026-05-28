# Notifinaja SDK

Draft Flutter SDK untuk integrasi awal dengan backend Notifinaja.

Fokus versi ini:

- Menyimpan konfigurasi dasar SDK
- Memanggil endpoint `POST /api/devices/register`
- Menyediakan helper `Notifinaja.init(...)`
- Menyediakan client manual jika app ingin kontrol lebih besar

## Install via local path

```yaml
dependencies:
  notifinaja_sdk:
    path: ../../packages/flutter-sdk
```

## Basic usage

```dart
import "package:notifinaja_sdk/notifinaja_sdk.dart";

await Notifinaja.init(
  apiKey: "pc_your_project_api_key",
  baseUrl: "http://10.0.2.2:3000",
  platform: DevicePlatform.android,
  userId: "user_123",
  appVersion: "1.0.0",
  deviceModel: "Pixel 8",
  getFcmToken: () async {
    // Ganti dengan FirebaseMessaging.instance.getToken()
    return "fcm_token_from_your_app";
  },
);
```

## Manual client usage

```dart
final client = NotifinajaClient(
  const NotifinajaConfig(
    apiKey: "pc_your_project_api_key",
    baseUrl: "http://10.0.2.2:3000",
  ),
);

await client.registerDevice(
  fcmToken: "fcm_token_from_your_app",
  platform: DevicePlatform.android,
  userIdentifier: "user_123",
  appVersion: "1.0.0",
  deviceModel: "Pixel 8",
);
```

## Next step

Versi draft ini belum mengikat langsung ke `firebase_messaging`. Tujuannya supaya integrasi HTTP ke backend selesai dulu, lalu plugin FCM bisa ditambahkan tanpa mengubah kontrak inti SDK.
