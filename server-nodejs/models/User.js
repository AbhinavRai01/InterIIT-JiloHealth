const mongoose = require('mongoose');

const medicalConditionsSchema = {
  diabetes: { type: Boolean, default: false },
  hypertension: { type: Boolean, default: false },
  arthritis: { type: Boolean, default: false },
  copd: { type: Boolean, default: false },
  heartDisease: { type: Boolean, default: false },
  none: { type: Boolean, default: false }
};

const userSchema = new mongoose.Schema({
  email: {
    type: String,
    required: true,
    unique: true,
    lowercase: true,
    trim: true
  },
  firebaseUid: {
    type: String,
    required: true,
    unique: true
  },
  age: {
    type: Number,
    min: 1,
    max: 150
  },
  weight: {
    type: Number,
    min: 1,
    max: 1000 // in kg
  },
  height: {
    type: Number,
    min: 1,
    max: 300 // in cm
  },
  biologicalSex: {
    type: String,
    enum: ['male', 'female', 'other', null],
    default: null
  },
  medicalConditions: {
    type: medicalConditionsSchema,
    default: () => ({
      diabetes: false,
      hypertension: false,
      arthritis: false,
      copd: false,
      heartDisease: false,
      none: false
    })
  },
  profileCompleted: {
    type: Boolean,
    default: false
  },
  createdAt: {
    type: Date,
    default: Date.now
  },
  updatedAt: {
    type: Date,
    default: Date.now
  }
});

// Update the updatedAt field before saving
userSchema.pre('save', function(next) {
  this.updatedAt = Date.now();
  next();
});

// Check if profile is complete
userSchema.methods.isProfileComplete = function() {
  return this.age != null && 
         this.weight != null && 
         this.height != null && 
         this.biologicalSex != null &&
         this.profileCompleted === true;
};

module.exports = mongoose.model('User', userSchema);

