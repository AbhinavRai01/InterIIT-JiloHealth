const mongoose = require('mongoose');

const dishSchema = new mongoose.Schema({
  dishName: {
    type: String,
    required: true
  },
  quantity: {
    type: String,
    required: true
  }
}, { _id: false });

const dietPreferencesSchema = new mongoose.Schema({
  foodPreference: {
    type: String,
    enum: ['Vegetarian', 'Eggetarian', 'Non-Vegetarian', 'Vegan'],
    required: true
  },
  regionalCuisine: {
    type: String,
    required: true
  },
  spiceTolerance: {
    type: String,
    enum: ['Low', 'Medium', 'High'],
    required: true
  },
  chewingDifficulty: {
    type: String,
    enum: ['Yes', 'No'],
    required: true
  },
  appetiteIssues: {
    type: String,
    enum: ['Normal Appetite', 'Low Appetite', 'High Appetite'],
    required: true
  },
  cookingPerson: {
    type: String,
    enum: ['Self', 'Caregiver/Family', 'Professional Cook'],
    required: true
  },
  mealFrequency: {
    type: String,
    enum: ['3 Main Meals', '5 Small Meals'],
    required: true
  },
  foodAllergies: {
    type: String,
    default: ''
  },
  dislikedIngredients: {
    type: String,
    default: ''
  }
}, { _id: false });

const dietSchema = new mongoose.Schema({
  user: {
    type: mongoose.Schema.Types.ObjectId,
    ref: 'User',
    required: true
  },
  breakfast: {
    type: [dishSchema],
    default: []
  },
  lunch: {
    type: [dishSchema],
    default: []
  },
  dinner: {
    type: [dishSchema],
    default: []
  },
  snack: {
    type: [dishSchema],
    default: []
  },
  preferences: {
    type: dietPreferencesSchema,
    required: true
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
dietSchema.pre('save', function(next) {
  this.updatedAt = Date.now();
  next();
});

module.exports = mongoose.model('Diet', dietSchema);

