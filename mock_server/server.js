const express = require('express');
const multer = require('multer');
const cors = require('cors');
const fs = require('fs');
const path = require('path');
const { nanoid } = require('nanoid');

const DB_FILE = path.join(__dirname, 'db.json');
const UPLOADS_DIR = path.join(__dirname, 'uploads');
if (!fs.existsSync(UPLOADS_DIR)) fs.mkdirSync(UPLOADS_DIR);

const app = express();
app.use(cors());
app.use(express.json());
app.use('/uploads', express.static(UPLOADS_DIR));

const storage = multer.diskStorage({
  destination: function (req, file, cb) {
    cb(null, UPLOADS_DIR);
  },
  filename: function (req, file, cb) {
    const id = Date.now() + '_' + file.originalname.replace(/[^a-zA-Z0-9._-]/g, '_');
    cb(null, id);
  }
});
const upload = multer({ storage });

function readDb() {
  try {
    const raw = fs.readFileSync(DB_FILE, 'utf8');
    return JSON.parse(raw || '[]');
  } catch (e) {
    return [];
  }
}

function writeDb(data) {
  fs.writeFileSync(DB_FILE, JSON.stringify(data, null, 2));
}

// GET /activities
app.get('/activities', (req, res) => {
  const db = readDb();
  res.json(db);
});

// POST /activities - multipart form with fields latitude, longitude, timestamp and image
app.post('/activities', upload.single('image'), (req, res) => {
  const { latitude, longitude, timestamp } = req.body;
  const file = req.file;
  if (!latitude || !longitude || !timestamp || !file) {
    return res.status(400).json({ error: 'Missing fields' });
  }

  const id = nanoid();
  const item = {
    id,
    latitude: parseFloat(latitude),
    longitude: parseFloat(longitude),
    timestamp,
    imageUrl: `/uploads/${file.filename}`
  };

  const db = readDb();
  db.unshift(item); // newest first
  writeDb(db);

  res.status(201).json(item);
});

// DELETE /activities/:id
app.delete('/activities/:id', (req, res) => {
  const id = req.params.id;
  const db = readDb();
  const idx = db.findIndex(x => x.id === id);
  if (idx === -1) return res.status(404).json({ error: 'Not found' });

  const [removed] = db.splice(idx, 1);
  // optionally delete image file
  if (removed && removed.imageUrl) {
    const imgPath = path.join(__dirname, removed.imageUrl);
    if (fs.existsSync(imgPath)) {
      try { fs.unlinkSync(imgPath); } catch (e) {}
    }
  }
  writeDb(db);
  res.status(204).send();
});

const PORT = process.env.PORT || 4000;
app.listen(PORT, () => console.log(`Mock server running on http://localhost:${PORT}`));
