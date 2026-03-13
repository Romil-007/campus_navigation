const mongoose = require('mongoose');
const bcrypt = require('bcryptjs');

const userSchema = new mongoose.Schema({
  email:    { type: String, required: true, unique: true, lowercase: true },
  password: { type: String, required: true },
  name:     { type: String, required: true },
  role:     { type: String, enum: ['admin', 'marker', 'user'], default: 'user' },
  campusId: { type: mongoose.Schema.Types.ObjectId, ref: 'Campus', default: null },
}, { timestamps: true });

// Hash password before save
userSchema.pre('save', async function (next) {
  if (!this.isModified('password')) return next();
  this.password = await bcrypt.hash(this.password, 10);
  next();
});

// Compare password method
userSchema.methods.comparePassword = async function (candidatePassword) {
  return bcrypt.compare(candidatePassword, this.password);
};

// Return safe user object (no password)
userSchema.methods.toSafe = function () {
  return {
    id: this._id,
    email: this.email,
    name: this.name,
    role: this.role,
    campusId: this.campusId,
  };
};

module.exports = mongoose.model('User', userSchema);
