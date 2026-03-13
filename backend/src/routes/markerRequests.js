const express = require('express');
const MarkerRequest = require('../models/MarkerRequest');
const User = require('../models/User');
const Campus = require('../models/Campus');
const { authMiddleware } = require('../middleware/auth');

const router = express.Router();

// POST /api/marker-requests  — any logged-in user can request marker access
router.post('/', authMiddleware, async (req, res) => {
  try {
    const { campusId, message } = req.body;
    if (!campusId) {
      return res.status(400).json({ error: 'campusId is required.' });
    }

    const campus = await Campus.findById(campusId);
    if (!campus) return res.status(400).json({ error: 'Invalid campus.' });

    // Already a marker for this campus?
    const user = await User.findById(req.user.id);
    if (user.role === 'marker' && String(user.campusId) === String(campusId)) {
      return res.status(409).json({ error: 'You are already a marker for this campus.' });
    }

    // Already have a pending request for this campus?
    const existing = await MarkerRequest.findOne({
      userId: req.user.id, campusId, status: 'pending',
    });
    if (existing) {
      return res.status(409).json({ error: 'You already have a pending request for this campus.' });
    }

    const request = await MarkerRequest.create({
      userId: req.user.id,
      campusId,
      message: message || '',
    });

    res.status(201).json({ message: 'Marker request submitted.', request });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to submit request.' });
  }
});

// GET /api/marker-requests  — admin sees all, users see their own
router.get('/', authMiddleware, async (req, res) => {
  try {
    const filter = req.user.role === 'admin' ? {} : { userId: req.user.id };
    if (req.query.status) filter.status = req.query.status;

    const requests = await MarkerRequest.find(filter)
      .populate('userId', 'name email')
      .populate('campusId', 'name shortName')
      .sort({ createdAt: -1 });

    res.json({ requests, count: requests.length });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to fetch requests.' });
  }
});

// PUT /api/marker-requests/:id/approve  — admin only
router.put('/:id/approve', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Only admins can approve requests.' });
    }

    const request = await MarkerRequest.findById(req.params.id);
    if (!request) return res.status(404).json({ error: 'Request not found.' });
    if (request.status !== 'pending') {
      return res.status(400).json({ error: `Request is already ${request.status}.` });
    }

    // Update request
    request.status = 'approved';
    request.reviewedBy = req.user.id;
    request.adminNote = req.body.adminNote || '';
    await request.save();

    // Promote user to marker
    await User.findByIdAndUpdate(request.userId, {
      role: 'marker',
      campusId: request.campusId,
    });

    res.json({ message: 'Request approved. User is now a marker.', request });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to approve request.' });
  }
});

// PUT /api/marker-requests/:id/reject  — admin only
router.put('/:id/reject', authMiddleware, async (req, res) => {
  try {
    if (req.user.role !== 'admin') {
      return res.status(403).json({ error: 'Only admins can reject requests.' });
    }

    const request = await MarkerRequest.findById(req.params.id);
    if (!request) return res.status(404).json({ error: 'Request not found.' });
    if (request.status !== 'pending') {
      return res.status(400).json({ error: `Request is already ${request.status}.` });
    }

    request.status = 'rejected';
    request.reviewedBy = req.user.id;
    request.adminNote = req.body.adminNote || '';
    await request.save();

    res.json({ message: 'Request rejected.', request });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Failed to reject request.' });
  }
});

module.exports = router;
