require('dotenv').config();

const express = require('express');
const cors = require('cors');
const connectDB = require('./data/db');

const authRoutes = require('./routes/auth');
const locationRoutes = require('./routes/locations');
const directionRoutes = require('./routes/directions');
const campusRoutes = require('./routes/campuses');
const markerRequestRoutes = require('./routes/markerRequests');

const app = express();
const PORT = process.env.PORT || 3000;

// ── Middleware ───────────────────────────────────────────────────────────────
app.use(cors());
app.use(express.json());

app.use((req, res, next) => {
  console.log(`${new Date().toISOString()} | ${req.method} ${req.url}`);
  next();
});

// ── Routes ──────────────────────────────────────────────────────────────────
app.use('/api/auth', authRoutes);
app.use('/api/locations', locationRoutes);
app.use('/api/directions', directionRoutes);
app.use('/api/campuses', campusRoutes);
app.use('/api/marker-requests', markerRequestRoutes);

app.get('/api/health', (req, res) => {
  res.json({ status: 'ok', timestamp: new Date().toISOString() });
});

app.use((req, res) => {
  res.status(404).json({ error: 'Endpoint not found.' });
});

// ── Connect to MongoDB & start server ───────────────────────────────────────
async function startServer() {
  await connectDB();

  app.listen(PORT, () => {
    console.log(`\n🏫 Campus Navigation API running on http://localhost:${PORT}`);
    console.log(`📍 Campuses: http://localhost:${PORT}/api/campuses`);
    console.log(`📍 Locations: http://localhost:${PORT}/api/locations`);
    console.log(`\nRun "npm run seed" to populate the database.\n`);
  });
}

startServer();
