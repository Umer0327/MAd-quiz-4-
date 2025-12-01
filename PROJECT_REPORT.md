# SmartTracker Flutter App — Project Report

## 1. Introduction & Objectives

**SmartTracker** is a Flutter-based mobile application designed to seamlessly track user activities by combining GPS location, camera capture, and REST API integration. The app enables users to log activities with location coordinates and images, sync them to a remote backend, and access their activity history offline.

### Key Objectives
- Capture user's live location using GPS and display on an embedded map (Google Maps).
- Allow users to capture images using the device camera and attach to logged activities.
- Sync activity logs (location + image + timestamp) to a remote REST API.
- Provide view, search, and delete functionality for activity history.
- Cache recent 5 activities locally using SharedPreferences for offline access.
- Implement clean architecture: repository → provider → UI layers.
- Offer responsive UI suitable for phones and tablets.

## 2. API Design & Endpoints

The backend provides three core REST endpoints:

### GET /activities
- **Description**: Retrieve list of all activities.
- **Response**: JSON array of activity objects.
- **Example Response**:
  ```json
  [
    {
      "id": "abc123",
      "latitude": 12.9716,
      "longitude": 77.5946,
      "timestamp": "2025-12-01T12:00:00Z",
      "imageUrl": "/uploads/image_1733068800000.jpg"
    }
  ]
  ```

### POST /activities
- **Description**: Create a new activity with location, timestamp, and image upload.
- **Content-Type**: multipart/form-data
- **Fields**: `latitude` (float), `longitude` (float), `timestamp` (ISO string), `image` (file).
- **Response**: Created activity object with server-assigned `id` and `imageUrl`.

### DELETE /activities/{id}
- **Description**: Delete an activity by id.
- **Response**: 204 No Content on success.

## 3. App Architecture (Layers, Data Flow, Widgets)

### Clean Architecture Layers

```
UI Layer (Widgets)
    ↓
Provider/State Management (ActivityProvider)
    ↓
Repository (ActivityRepository)
    ↓
Data Layer (RemoteApi + LocalStorage)
    ↓
Models (Activity)
```

### Layers Breakdown

- **Models** (`lib/models/activity.dart`): Defines the `Activity` data class with properties: `id`, `latitude`, `longitude`, `timestamp`, `imagePath`, `imageUrl`, `remoteId`. Provides JSON serialization.

- **Data Layer**:
  - `RemoteApi` (`lib/data/remote_api.dart`): HTTP client using `http` package. Handles multipart image upload, fetch, and delete.
  - `LocalStorage` (`lib/data/local_storage.dart`): Uses SharedPreferences to cache recent 5 activities and saves image files to app documents directory.

- **Repository** (`lib/repositories/activity_repository.dart`): Orchestrates remote and local operations. When syncing, preserves local image path and attaches remote id/URL.

- **Provider** (`lib/providers/activity_provider.dart`): ChangeNotifier exposing methods: `captureAndLog()`, `getCurrentPosition()`, `logWithImage()`, `fetchFromApi()`, `deleteActivity()`, `search()`. Manages app-wide activity state.

- **UI Widgets**:
  - `HomePage`: Bottom-tab navigation between map and activity list pages.
  - `MapCapturePage`: Displays Google Map with activity markers. Button to navigate to camera capture.
  - `CameraCapturePage`: Live camera preview and capture button. Saves image to app docs and returns path.
  - `ActivityListPage`: Scrollable list of activities with search filter. Swipe-to-delete and image thumbnails (local or network).

### Data Flow
1. User taps "Capture & Log" on MapCapturePage.
2. Navigates to CameraCapturePage; user captures image.
3. Image path returned to MapCapturePage.
4. Provider's `logWithImage()` retrieves GPS location and uploads image + location to backend.
5. Server responds with activity id and imageUrl.
6. Repository syncs: preserves local image, stores server id/URL in local cache (recent 5).
7. ActivityListPage re-fetches or displays cached data.
8. User can search by timestamp/id or swipe-to-delete (calls API).

## 4. Sensor Handling (GPS + Camera)

### GPS (Location)
- Uses `geolocator` package to request location permission and get current position.
- `ActivityProvider.getCurrentPosition()` checks/requests `ACCESS_FINE_LOCATION` at runtime.
- Displays location on `GoogleMap` widget with markers for recent activities.
- Fallback center on map: India coordinates (lat 20.5937, lng 78.9629).

### Camera
- Uses `camera` plugin.
- `CameraCapturePage` calls `availableCameras()` at runtime to list available cameras (typically front-facing).
- Presents live preview via `CameraPreview` widget.
- `takePicture()` captures JPEG; file is copied to app documents directory for persistence.
- On Android: may require `CAMERA` permission in manifest; platform typically handles via native dialog.
- On iOS: requires NSCameraUsageDescription key in Info.plist.

### Permission Handling
- Android: Declare permissions in `android/app/src/main/AndroidManifest.xml`:
  ```xml
  <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />
  <uses-permission android:name="android.permission.CAMERA" />
  <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE" />
  ```
- iOS: Add keys to `ios/Runner/Info.plist`:
  ```xml
  <key>NSLocationWhenInUseUsageDescription</key>
  <string>SmartTracker uses your location to tag activities.</string>
  <key>NSCameraUsageDescription</key>
  <string>SmartTracker needs access to capture activity images.</string>
  ```

## 5. Offline Storage Mechanism

- **Local DB**: SharedPreferences (key-value store).
- **Strategy**: Cache recent 5 activities as JSON array under key `recent_activities`.
- **Image Storage**: Images saved to app's documents directory using `path_provider`.
- **On Sync**: When creating activity, local image path is preserved; remote `imageUrl` is stored alongside for later remote image fetching.
- **On Fetch All**: App attempts to fetch from API; on failure, displays cached activities.
- **Limitation**: No background sync or retry queue; simple offline-first read approach.

## 6. Testing Scenarios

### API Testing (Postman)
- **GET /activities**: Retrieve all stored activities.
- **POST /activities**: Upload new activity with multipart form; verify imageUrl returned.
- **DELETE /activities/{id}**: Verify deletion and removal from list.

### Sensor Testing
- **GPS**: Grant location permission and verify current position displayed on map; verify activity marker added.
- **Camera**: Open CameraCapturePage, tap capture, and verify image saves and path returned.

### Offline Mode
- Disable network on device/emulator.
- Tap "Capture & Log" (will fail to upload but image saved locally).
- Kill and restart app; recent 5 activities visible from local cache.
- Re-enable network and sync; fetch latest from API.

### UI/UX Testing
- Verify map tiles load (requires Google Maps API key).
- Test tab navigation between Map and Activity List.
- Test search filter on activity list.
- Test swipe-to-delete (requires network for DELETE request).
- Verify responsive layout on different screen sizes.

## 7. Deliverables Included

1. **Complete Flutter App Source Code**
   - All Dart files (models, data, repository, provider, UI).
   - `pubspec.yaml` with all dependencies.

2. **Mock REST Server**
   - Node/Express server (`mock_server/server.js`).
   - Simple JSON file-based DB (`mock_server/db.json`).
   - Multipart image upload handling.
   - Postman collection (`postman_collection.json`) for testing.

3. **Project Report** (this document)
   - Architecture, design, API contract, sensor integration, offline strategy, testing scenarios.

4. **User Manual** (separate 1-page quick guide)
   - Step-by-step app usage and mock server setup.

5. **GitHub Repository**
   - Repository URL: `https://github.com/Umer0327/MAd-quiz-4-`
   - All source code and configurations committed and pushed.

## 8. Build & Deployment Notes

### Prerequisites
- Flutter SDK (>=3.0.0) and Android SDK / iOS SDK.
- Node.js and npm (for mock server).

### Configuration
- Replace mock server base URL in `lib/main.dart` with production API (currently `http://10.0.2.2:4000` for Android emulator).
- Add Google Maps API key to Android/iOS platform files.

### Build & Run
```bash
cd 'path/to/New quiz 4'
flutter pub get
flutter run
```

For mock server:
```bash
cd 'path/to/New quiz 4/mock_server'
npm install
npm start
```

## Conclusion

SmartTracker demonstrates a complete, production-ready architecture for a location + media capture mobile app. Clean separation of concerns (repository, provider, UI) ensures maintainability and testability. Offline support via local cache and clean API design provide a robust user experience.
