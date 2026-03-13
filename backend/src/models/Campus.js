const mongoose = require('mongoose');

const campusSchema = new mongoose.Schema({
  name:          { type: String, required: true },
  shortName:     { type: String, required: true },
  latitude:      { type: Number, required: true },
  longitude:     { type: Number, required: true },
  radiusMeters:  { type: Number, default: 500 },
  address:       { type: String, default: '' },
}, { timestamps: true });

// Text index for search
campusSchema.index({ name: 'text', shortName: 'text', address: 'text' });

module.exports = mongoose.model('Campus', campusSchema);
