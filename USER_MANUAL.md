# SmartTracker — 1-Page User Manual

## Getting Started

**SmartTracker** logs your activities with GPS location and camera images. Here's how to use it:

### Installation & Setup

1. **Install Flutter**: Download and install Flutter SDK from https://flutter.dev/docs/get-started/install.
2. **Clone Repository**: 
   ```bash
   git clone https://github.com/Umer0327/MAd-quiz-4-.git
   cd "New quiz 4"
   ```
3. **Install Dependencies**:
   ```bash
   flutter pub get
   ```
4. **Add Google Maps API Key** (optional for testing):
   - Android: Add `<meta-data android:name="com.google.android.geo.API_KEY" android:value="YOUR_KEY"/>` in `android/app/src/main/AndroidManifest.xml`.
   - iOS: Follow `google_maps_flutter` docs.

5. **Run the App**:
   - Start Android emulator or connect a device.
   ```bash
   flutter run
   ```

### Using the App

**Home Page (Two Tabs)**

1. **Map Tab**
   - View recent activities as markers on Google Map.
   - Tap **"Capture & Log"** button.
   - Grant location and camera permissions when prompted.

2. **Camera Capture**
   - Live camera preview appears.
   - Tap the **camera icon** to capture an image.
   - Image is automatically saved and the app uploads it with your current GPS location to the server.

3. **Activity List Tab**
   - See all logged activities with timestamps and location coordinates.
   - **Search**: Type in the search box to filter by date or ID.
   - **Delete**: Swipe left on an activity to delete it.
   - **Pull-to-Refresh**: Swipe down to sync with the server.

### Mock Server (for Testing)

1. **Start the Server**:
   ```bash
   cd mock_server
   npm install  # first time only
   npm start
   ```
   Server runs at `http://localhost:4000`.

2. **Test with Postman**:
   - Import `postman_collection.json` into Postman.
   - Use endpoints:
     - `GET http://localhost:4000/activities` — list all.
     - `POST http://localhost:4000/activities` — create (multipart: latitude, longitude, timestamp, image).
     - `DELETE http://localhost:4000/activities/<id>` — delete by id.

3. **App Configuration**:
   - Android emulator: App uses `http://10.0.2.2:4000` (default in `lib/main.dart`).
   - Physical device: Replace base URL in `lib/main.dart` with your machine's LAN IP (e.g., `http://192.168.1.100:4000`).

### Key Features

- **GPS Tracking**: Real-time location capture with map display.
- **Camera Integration**: Snap photos directly from the app.
- **Offline Support**: Recent 5 activities cached locally; accessible without network.
- **Search & Filter**: Find activities by timestamp or ID.
- **Sync to Cloud**: All activities synced to REST API.
- **Delete Activities**: Remove entries from server and local cache.

### Troubleshooting

| Issue | Solution |
|-------|----------|
| Camera not available | Test on physical device; emulator camera support is limited. |
| Map tiles blank | Add valid Google Maps API key to native platform files. |
| Can't reach server | On emulator, use `http://10.0.2.2:4000`. On device, ensure PC firewall allows port 4000 and use PC LAN IP. |
| Permission denied | Grant location & camera permissions in device settings. |

### Support

For issues or details, refer to `PROJECT_REPORT.md` and `README.md` in the repository.

---

**Repository**: https://github.com/Umer0327/MAd-quiz-4-
