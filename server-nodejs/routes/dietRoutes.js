const express = require('express');
const router = express.Router();
const {
  createDiet,
  getUserDiets,
  getDietById,
  updateDiet,
  deleteDiet
} = require('../controllers/dietController');

// Create a new diet
router.post('/', createDiet);

// Get all diets for a user
router.get('/user/:firebaseUid', getUserDiets);

// Get a single diet by ID
router.get('/:id', getDietById);

// Update a diet
router.put('/:id', updateDiet);

// Delete a diet
router.delete('/:id', deleteDiet);

module.exports = router;

