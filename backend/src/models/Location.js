const mongoose = require('mongoose');

const locationSchema = new mongoose.Schema({
  campusId:       { type: mongoose.Schema.Types.ObjectId, ref: 'Campus', required: true },
  name:           { type: String, required: true },
  category:       { type: String, required: true },
  latitude:       { type: Number, required: true },
  longitude:      { type: Number, required: true },
  description:    { type: String, default: '' },
  imageUrl:       { type: String, default: '' },
  operatingHours: { type: String, default: '' },
  floor:          { type: String, default: '' },
  facilities:     { type: [String], default: [] },
}, { timestamps: true });

locationSchema.index({ name: 'text', category: 'text', description: 'text' });

module.exports = mongoose.model('Location', locationSchema);
