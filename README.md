# SmartTracker (Flutter)

This is a minimal Flutter example for the SmartTracker app requirements:
- Track live location using GPS and show it on a map (OpenStreetMap via `flutter_map`).
- Capture image via device camera and attach to logged activity.
- Sync activities (location + image + timestamp) to a REST API backend.
- View, search, delete activity history fetched from API.
- Cache recent 5 activities locally using `shared_preferences`.

## Files created
- `lib/main.dart` - app entry and provider setup
- `lib/models/activity.dart` - activity model
- `lib/data/remote_api.dart` - remote API client (HTTP + multipart image upload)
- `lib/data/local_storage.dart` - local cache helper
- `lib/repositories/activity_repository.dart` - repository coordinating remote/local
- `lib/providers/activity_provider.dart` - ChangeNotifier state
- `lib/ui/*` - UI pages: home, map capture, activity list

## Setup & run
1. Install Flutter SDK and set up environment.
2. From repo root run:

```powershell
flutter pub get
flutter run
```

3. Configure permissions:
- Android: add `ACCESS_FINE_LOCATION`, `CAMERA`, `WRITE_EXTERNAL_STORAGE` in `android/app/src/main/AndroidManifest.xml` and request runtime permissions.
- iOS: add `NSCameraUsageDescription`, `NSLocationWhenInUseUsageDescription` to `Info.plist`.

4. Configure your backend API base URL in `lib/main.dart` (replace `https://example.com/api`).

## Notes
- `flutter_map` uses OpenStreetMap tiles (no API key required).
 - The app now uses `google_maps_flutter`. You must provide an API key for Android/iOS to show Google Maps tiles.
- The `RemoteApi` expects endpoints like:
  - `GET /activities` -> return JSON list of activities
  - `POST /activities` -> accept multipart form with fields `latitude`, `longitude`, `timestamp`, `image` and return created activity JSON
  - `DELETE /activities/{id}` -> delete activity

### Notes on camera and maps
- Camera: This scaffold uses the `camera` plugin and a dedicated `CameraCapturePage` which presents a live preview and captures a photo. `availableCameras()` runs at runtime; ensure camera permission is granted.
- Google Maps: Add your API keys in the native platform files:
  - Android: add `meta-data` with your API key in `android/app/src/main/AndroidManifest.xml` inside `<application>`:
    ```xml
    <meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_API_KEY"/>
    ```
  - iOS: add your API key in `AppDelegate` or project settings as per `google_maps_flutter` docs.

### Platform permission snippets
Add these permission entries to the native platform files so the app can use GPS, Camera and access storage when needed.

Android (`android/app/src/main/AndroidManifest.xml`) - add under the `<manifest>` root and inside `<application>` for the meta-data key:
```xml
<!-- Add these inside <manifest> -->
<uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
<uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />
<uses-permission android:name="android.permission.CAMERA" />
<uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE" />
<uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />

<!-- Inside <application> add your Google Maps API key -->
<meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_API_KEY"/>
```

Notes for Android 10+ and scoped storage: `WRITE_EXTERNAL_STORAGE` may not be required on modern Android versions when using app-specific directories (we save images to app documents directory). For runtime permission handling request `ACCESS_FINE_LOCATION` and `CAMERA` as shown below.

iOS (`ios/Runner/Info.plist`) - add the following keys with user-facing messages:
```xml
<key>NSCameraUsageDescription</key>
<string>SmartTracker needs access to your camera to capture activity images.</string>
<key>NSPhotoLibraryAddUsageDescription</key>
<string>SmartTracker saves captured photos to the app library.</string>
<key>NSLocationWhenInUseUsageDescription</key>
<string>SmartTracker uses your location to tag activities with coordinates.</string>
```

Runtime permission example (Dart) — request location permission using `geolocator`:
```dart
import 'package:geolocator/geolocator.dart';

Future<Position> ensureLocationPermission() async {
  LocationPermission permission = await Geolocator.checkPermission();
  if (permission == LocationPermission.denied) {
    permission = await Geolocator.requestPermission();
  }
  if (permission == LocationPermission.deniedForever || permission == LocationPermission.denied) {
    throw Exception('Location permission denied');
  }
  return Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
}
```

Camera runtime permissions: the `camera` plugin typically triggers the platform permission prompts when the camera is accessed. If you want explicit Dart-level permission control, add the `permission_handler` package and request `Permission.camera` before initializing the camera controller.

Emulator notes:
- On Android emulator use `http://10.0.2.2:4000` as the backend URL (set in `lib/main.dart`).
- On a physical device replace the backend base URL with your machine's LAN IP (e.g., `http://192.168.1.100:4000`).

### Testing with the mock server
- The mock server runs on port `4000` by default. When testing in an Android emulator set the app's API base URL to `http://10.0.2.2:4000` (this is used in `lib/main.dart` by default). On iOS simulator or desktop use `http://localhost:4000`.

Backend responses provide an `id` and `imageUrl` for uploaded images. The app caches the local image path (so the image displays immediately) and stores `imageUrl`/`id` returned by server for later remote fetches.

This scaffold is intentionally minimal and focuses on clean architecture (repository → provider → UI). You can expand error handling, robust offline syncing, and UI polish as next steps.
