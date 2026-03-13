const express = require('express');
const https = require('https');

const router = express.Router();

// GET /api/directions - Get walking directions between two points
// Query params: originLat, originLng, destLat, destLng
router.get('/', (req, res) => {
  const { originLat, originLng, destLat, destLng } = req.query;

  if (!originLat || !originLng || !destLat || !destLng) {
    return res.status(400).json({
      error: 'All parameters required: originLat, originLng, destLat, destLng',
    });
  }

  const apiKey = process.env.GOOGLE_MAPS_API_KEY;

  // If no Google Maps API key, return a mock direction response
  if (!apiKey || apiKey === 'YOUR_GOOGLE_MAPS_API_KEY_HERE') {
    return res.json(getMockDirections(
      parseFloat(originLat), parseFloat(originLng),
      parseFloat(destLat), parseFloat(destLng)
    ));
  }

  // Real Google Directions API call
  const url = `https://maps.googleapis.com/maps/api/directions/json?origin=${originLat},${originLng}&destination=${destLat},${destLng}&mode=walking&key=${apiKey}`;

  https.get(url, (apiRes) => {
    let data = '';
    apiRes.on('data', (chunk) => (data += chunk));
    apiRes.on('end', () => {
      try {
        const parsed = JSON.parse(data);
        if (parsed.routes && parsed.routes.length > 0) {
          const route = parsed.routes[0];
          const leg = route.legs[0];
          res.json({
            distance: leg.distance.text,
            distanceValue: leg.distance.value,
            duration: leg.duration.text,
            durationValue: leg.duration.value,
            polyline: route.overview_polyline.points,
            steps: leg.steps.map((s) => ({
              instruction: s.html_instructions,
              distance: s.distance.text,
              duration: s.duration.text,
            })),
          });
        } else {
          res.status(404).json({ error: 'No route found.' });
        }
      } catch (e) {
        res.status(500).json({ error: 'Failed to parse directions response.' });
      }
    });
  }).on('error', (err) => {
    res.status(500).json({ error: 'Failed to fetch directions.' });
  });
});

// Mock directions when Google API key is not configured
function getMockDirections(originLat, originLng, destLat, destLng) {
  const R = 6371e3; // Earth radius in meters
  const toRad = (deg) => (deg * Math.PI) / 180;

  const dLat = toRad(destLat - originLat);
  const dLng = toRad(destLng - originLng);
  const a =
    Math.sin(dLat / 2) ** 2 +
    Math.cos(toRad(originLat)) * Math.cos(toRad(destLat)) * Math.sin(dLng / 2) ** 2;
  const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
  const distance = R * c; // meters

  const walkingSpeed = 1.4; // m/s (~5 km/h)
  const duration = distance / walkingSpeed; // seconds

  // Generate intermediate points for polyline
  const points = [];
  const steps = 5;
  for (let i = 0; i <= steps; i++) {
    const fraction = i / steps;
    points.push({
      lat: originLat + (destLat - originLat) * fraction,
      lng: originLng + (destLng - originLng) * fraction,
    });
  }

  return {
    distance: distance > 1000 ? `${(distance / 1000).toFixed(1)} km` : `${Math.round(distance)} m`,
    distanceValue: Math.round(distance),
    duration: duration > 60 ? `${Math.round(duration / 60)} mins` : `${Math.round(duration)} secs`,
    durationValue: Math.round(duration),
    polyline: null, // No encoded polyline for mock
    polylinePoints: points, // Raw lat/lng points instead
    steps: [
      { instruction: 'Head towards destination', distance: `${Math.round(distance)} m`, duration: `${Math.round(duration / 60)} mins` },
    ],
    isMock: true,
  };
}

module.exports = router;
