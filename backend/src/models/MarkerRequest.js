const mongoose = require('mongoose');

const markerRequestSchema = new mongoose.Schema({
  userId:    { type: mongoose.Schema.Types.ObjectId, ref: 'User', required: true },
  campusId:  { type: mongoose.Schema.Types.ObjectId, ref: 'Campus', required: true },
  status:    { type: String, enum: ['pending', 'approved', 'rejected'], default: 'pending' },
  message:   { type: String, default: '' },          // reason from requester
  adminNote: { type: String, default: '' },          // note from admin on approve/reject
  reviewedBy: { type: mongoose.Schema.Types.ObjectId, ref: 'User', default: null },
}, { timestamps: true });

module.exports = mongoose.model('MarkerRequest', markerRequestSchema);
