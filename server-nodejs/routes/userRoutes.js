const express = require('express');
const router = express.Router();
const {
  createOrGetUser,
  getUser,
  updateUserProfile,
  getAllUsers
} = require('../controllers/userController');

// Create or get user (used after login/signup)
router.post('/', createOrGetUser);

// Get user by email or firebaseUid
router.get('/', getUser);

// Update user profile
router.put('/:firebaseUid', updateUserProfile);

// Get all users (for testing)
router.get('/all', getAllUsers);

module.exports = router;

