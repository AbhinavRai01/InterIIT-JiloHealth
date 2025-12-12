const User = require('../models/User');

// Create or get user
exports.createOrGetUser = async (req, res) => {
  console.log('[ENDPOINT] POST /api/users - Create or Get User');
  try {
    const { email, firebaseUid } = req.body;

    if (!email || !firebaseUid) {
      return res.status(400).json({
        success: false,
        message: 'Email and firebaseUid are required'
      });
    }

    // Check if user exists
    let user = await User.findOne({ 
      $or: [
        { email: email.toLowerCase() },
        { firebaseUid: firebaseUid }
      ]
    });

    if (user) {
      // User exists, return it
      console.log(`[ENDPOINT] User found: ${email}`);
      return res.status(200).json({
        success: true,
        message: 'User found',
        user: user
      });
    }

    // Create new user
    console.log(`[ENDPOINT] Creating new user: ${email}`);
    user = new User({
      email: email.toLowerCase(),
      firebaseUid: firebaseUid,
      profileCompleted: false
    });

    await user.save();
    console.log(`[ENDPOINT] User created successfully: ${email}`);

    return res.status(201).json({
      success: true,
      message: 'User created successfully',
      user: user
    });
  } catch (error) {
    console.error('Error creating/getting user:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Get user by email or firebaseUid
exports.getUser = async (req, res) => {
  console.log('[ENDPOINT] GET /api/users - Get User');
  try {
    const { email, firebaseUid } = req.query;

    if (!email && !firebaseUid) {
      return res.status(400).json({
        success: false,
        message: 'Either email or firebaseUid is required'
      });
    }

    const query = {};
    if (email) query.email = email.toLowerCase();
    if (firebaseUid) query.firebaseUid = firebaseUid;

    const user = await User.findOne(query);

    if (!user) {
      console.log(`[ENDPOINT] User not found: ${email || firebaseUid}`);
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    console.log(`[ENDPOINT] User retrieved: ${user.email}`);
    return res.status(200).json({
      success: true,
      user: user
    });
  } catch (error) {
    console.error('Error getting user:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Update user profile
exports.updateUserProfile = async (req, res) => {
  console.log('[ENDPOINT] PUT /api/users/:firebaseUid - Update User Profile');
  try {
    const { firebaseUid } = req.params;
    const { age, weight, height, biologicalSex, medicalConditions } = req.body;

    if (!firebaseUid) {
      return res.status(400).json({
        success: false,
        message: 'firebaseUid is required'
      });
    }

    const user = await User.findOne({ firebaseUid });

    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }

    // Update fields
    if (age !== undefined) user.age = age;
    if (weight !== undefined) user.weight = weight;
    if (height !== undefined) user.height = height;
    if (biologicalSex !== undefined) user.biologicalSex = biologicalSex;
    if (medicalConditions !== undefined) {
      user.medicalConditions = {
        ...user.medicalConditions,
        ...medicalConditions
      };
    }

    // Check if profile is complete
    if (user.age && user.weight && user.height && user.biologicalSex) {
      user.profileCompleted = true;
    }

    await user.save();
    console.log(`[ENDPOINT] User profile updated: ${user.email}`);

    return res.status(200).json({
      success: true,
      message: 'User profile updated successfully',
      user: user
    });
  } catch (error) {
    console.error('Error updating user profile:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Get all users (for testing/admin purposes)
exports.getAllUsers = async (req, res) => {
  console.log('[ENDPOINT] GET /api/users/all - Get All Users');
  try {
    const users = await User.find().select('-__v');
    console.log(`[ENDPOINT] Retrieved ${users.length} users`);
    return res.status(200).json({
      success: true,
      count: users.length,
      users: users
    });
  } catch (error) {
    console.error('Error getting all users:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

