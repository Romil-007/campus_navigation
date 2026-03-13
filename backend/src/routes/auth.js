const express = require('express');
const jwt = require('jsonwebtoken');
const User = require('../models/User');
const Campus = require('../models/Campus');

const router = express.Router();
const JWT_SECRET = process.env.JWT_SECRET || 'campus_nav_secret_key_2024';

function signToken(user) {
  return jwt.sign(
    { id: user._id, email: user.email, name: user.name, role: user.role, campusId: user.campusId },
    JWT_SECRET,
    { expiresIn: '24h' }
  );
}

// POST /api/auth/register
router.post('/register', async (req, res) => {
  try {
    const { email, password, name } = req.body;
    if (!email || !password || !name) {
      return res.status(400).json({ error: 'Email, password, and name are required.' });
    }

    const existing = await User.findOne({ email });
    if (existing) {
      return res.status(409).json({ error: 'User with this email already exists.' });
    }

    // Everyone registers as a regular 'user'. To become a marker,
    // they must submit a marker request which an admin approves.
    const user = new User({ email, password, name, role: 'user' });
    await user.save();

    const token = signToken(user);
    res.status(201).json({ message: 'Registered successfully.', token, user: user.toSafe() });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

// POST /api/auth/login
router.post('/login', async (req, res) => {
  try {
    const { email, password } = req.body;
    if (!email || !password) {
      return res.status(400).json({ error: 'Email and password are required.' });
    }

    const user = await User.findOne({ email });
    if (!user) return res.status(401).json({ error: 'Invalid email or password.' });

    const isMatch = await user.comparePassword(password);
    if (!isMatch) return res.status(401).json({ error: 'Invalid email or password.' });

    const token = signToken(user);
    res.json({ message: 'Login successful.', token, user: user.toSafe() });
  } catch (err) {
    console.error(err);
    res.status(500).json({ error: 'Internal server error.' });
  }
});

module.exports = router;
