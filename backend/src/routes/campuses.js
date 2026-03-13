const express = require('express');
const Campus = require('../models/Campus');
const Location = require('../models/Location');

const router = express.Router();

// GET /api/campuses
router.get('/', async (req, res) => {
  try {
    const campuses = await Campus.find().sort({ name: 1 });
    res.json({ campuses, count: campuses.length });
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch campuses.' });
  }
});

// GET /api/campuses/search?q=query
router.get('/search', async (req, res) => {
  try {
    const { q } = req.query;
    if (!q) return res.status(400).json({ error: 'Search query "q" is required.' });

    const regex = new RegExp(q, 'i');
    const results = await Campus.find({
      $or: [{ name: regex }, { shortName: regex }, { address: regex }],
    });
    res.json({ results, count: results.length });
  } catch (err) {
    res.status(500).json({ error: 'Search failed.' });
  }
});

// GET /api/campuses/:id
router.get('/:id', async (req, res) => {
  try {
    const campus = await Campus.findById(req.params.id);
    if (!campus) return res.status(404).json({ error: 'Campus not found.' });
    res.json({ campus });
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch campus.' });
  }
});

// GET /api/campuses/:id/locations
router.get('/:id/locations', async (req, res) => {
  try {
    const campus = await Campus.findById(req.params.id);
    if (!campus) return res.status(404).json({ error: 'Campus not found.' });

    const locations = await Location.find({ campusId: req.params.id });
    res.json({ campus, locations, count: locations.length });
  } catch (err) {
    res.status(500).json({ error: 'Failed to fetch locations.' });
  }
});

module.exports = router;
