# SmartTracker Mock Server

A minimal Node/Express mock server to test SmartTracker REST endpoints.

Install and run:

```powershell
cd mock_server
npm install
npm start
```

Endpoints:
- `GET /activities` - returns list of activities
- `POST /activities` - multipart form: `latitude`, `longitude`, `timestamp`, `image` (file). Returns created activity JSON with `id` and `imageUrl`.
- `DELETE /activities/:id` - deletes an activity

Uploaded images are stored in `mock_server/uploads` and activity data is stored in `mock_server/db.json`.
