const express = require('express');
const Location = require('../models/Location');
const Campus = require('../models/Campus');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// Haversine distance (meters)
function haversine(lat1, lng1, lat2, lng2) {
  const R = 6371e3;
  const toRad = (d) => (d * Math.PI) / 180;
  const dLat = toRad(lat2 - lat1);
  const dLng = toRad(lng2 - lng1);
  const a = Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(lat1)) * Math.cos(toRad(lat2)) * Math.sin(dLng / 2) ** 2;
  return R * 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
}

// GET /api/locations?campusId=optional
router.get('/', async (req, res) => {
  try {
    const filter = req.query.campusId ? { campusId: req.query.campusId } : {};
    const locations = await Location.find(filter).sort({ name: 1 });
    res.json({ locations, count: locations.length });
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch locations.' });
  }
});

// GET /api/locations/search?q=query&campusId=optional
router.get('/search', async (req, res) => {
  try {
    const { q, campusId } = req.query;
    if (!q) return res.status(400).json({ error: 'Search query "q" is required.' });

    const regex = new RegExp(q, 'i');
    const filter = {
      $or: [{ name: regex }, { category: regex }, { description: regex }],
    };
    if (campusId) filter.campusId = campusId;

    const results = await Location.find(filter);
    res.json({ results, count: results.length });
  } catch (err) {
    res.status(500).json({ error: 'Search failed.' });
  }
});

// GET /api/locations/:id
router.get('/:id', async (req, res) => {
  try {
    const location = await Location.findById(req.params.id);
    if (!location) return res.status(404).json({ error: 'Location not found.' });
    res.json({ location });
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch location.' });
  }
});

// POST /api/locations
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { name, category, latitude, longitude, campusId, description, imageUrl, operatingHours, floor, facilities } = req.body;

    if (!name || !category || latitude === undefined || longitude === undefined || !campusId) {
      return res.status(400).json({ error: 'Name, category, latitude, longitude, and campusId are required.' });
    }

    const lat = parseFloat(latitude);
    const lng = parseFloat(longitude);

    const campus = await Campus.findById(campusId);
    if (!campus) return res.status(400).json({ error: 'Invalid campusId.' });

    // Marker role: must be their campus and within boundary
    if (req.user.role === 'marker') {
      if (String(req.user.campusId) !== String(campusId)) {
        return res.status(403).json({ error: 'You can only add locations to your assigned campus.' });
      }
      if (haversine(campus.latitude, campus.longitude, lat, lng) > campus.radiusMeters) {
        return res.status(400).json({ error: 'Coordinates are outside your campus boundary.' });
      }
    }

    const location = await Location.create({
      campusId, name, category, latitude: lat, longitude: lng,
      description: description || '', imageUrl: imageUrl || '',
      operatingHours: operatingHours || '', floor: floor || '',
      facilities: facilities || [],
    });

    res.status(201).json({ message: 'Location created successfully.', location });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to create location.' });
  }
});

// PUT /api/locations/:id
router.put('/:id', authMiddleware, async (req, res) => {
  try {
    const existing = await Location.findById(req.params.id);
    if (!existing) return res.status(404).json({ error: 'Location not found.' });

    if (req.user.role === 'marker' && String(existing.campusId) !== String(req.user.campusId)) {
      return res.status(403).json({ error: 'You can only edit locations in your assigned campus.' });
    }

    const updates = req.body;
    if (updates.latitude) updates.latitude = parseFloat(updates.latitude);
    if (updates.longitude) updates.longitude = parseFloat(updates.longitude);

    // If marker changes coords, verify still within campus
    if (req.user.role === 'marker' && (updates.latitude || updates.longitude)) {
      const campus = await Campus.findById(req.user.campusId);
      const lat = updates.latitude || existing.latitude;
      const lng = updates.longitude || existing.longitude;
      if (campus && haversine(campus.latitude, campus.longitude, lat, lng) > campus.radiusMeters) {
        return res.status(400).json({ error: 'Coordinates are outside your campus boundary.' });
      }
    }

    const updated = await Location.findByIdAndUpdate(req.params.id, updates, { new: true });
    res.json({ message: 'Location updated successfully.', location: updated });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to update location.' });
  }
});

// DELETE /api/locations/:id
router.delete('/:id', authMiddleware, async (req, res) => {
  try {
    const existing = await Location.findById(req.params.id);
    if (!existing) return res.status(404).json({ error: 'Location not found.' });

    if (req.user.role === 'marker' && String(existing.campusId) !== String(req.user.campusId)) {
      return res.status(403).json({ error: 'You can only delete locations in your assigned campus.' });
    }

    await Location.findByIdAndDelete(req.params.id);
    res.json({ message: 'Location deleted successfully.' });
  } catch (err) {
    res.status(500).json({ error: 'Failed to delete location.' });
  }
});

module.exports = router;
