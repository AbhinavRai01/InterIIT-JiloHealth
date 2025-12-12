const Diet = require('../models/Diet');
const User = require('../models/User');

// Generate dummy diet based on preferences
const generateDummyDiet = (preferences) => {
  const { foodPreference, regionalCuisine, spiceTolerance, chewingDifficulty, appetiteIssues, mealFrequency } = preferences;
  
  // Dummy diet generation logic
  const isSoftDiet = chewingDifficulty === 'Yes';
  const isLowAppetite = appetiteIssues === 'Low Appetite';
  const isHighAppetite = appetiteIssues === 'High Appetite';
  
  let breakfast = [];
  let lunch = [];
  let dinner = [];
  let snack = [];
  
  // Breakfast options
  if (regionalCuisine.includes('South Indian')) {
    breakfast = isSoftDiet 
      ? [{ dishName: 'Soft Idli', quantity: '2 pieces' }, { dishName: 'Sambar', quantity: '1 bowl' }]
      : [{ dishName: 'Dosa', quantity: '2 pieces' }, { dishName: 'Coconut Chutney', quantity: '2 tbsp' }];
  } else if (regionalCuisine.includes('North Indian')) {
    breakfast = isSoftDiet
      ? [{ dishName: 'Dalia', quantity: '1 bowl' }, { dishName: 'Boiled Egg', quantity: '1 piece' }]
      : [{ dishName: 'Paratha', quantity: '2 pieces' }, { dishName: 'Curd', quantity: '1 bowl' }];
  } else {
    breakfast = isSoftDiet
      ? [{ dishName: 'Oatmeal', quantity: '1 bowl' }, { dishName: 'Banana', quantity: '1 piece' }]
      : [{ dishName: 'Toast', quantity: '2 slices' }, { dishName: 'Butter', quantity: '1 tsp' }];
  }
  
  // Lunch options
  if (foodPreference === 'Vegetarian') {
    lunch = isSoftDiet
      ? [{ dishName: 'Dal Khichdi', quantity: '1 bowl' }, { dishName: 'Raita', quantity: '1 bowl' }]
      : [{ dishName: 'Rice', quantity: '1 bowl' }, { dishName: 'Dal', quantity: '1 bowl' }, { dishName: 'Vegetable Curry', quantity: '1 bowl' }];
  } else if (foodPreference === 'Non-Vegetarian') {
    lunch = isSoftDiet
      ? [{ dishName: 'Chicken Soup', quantity: '1 bowl' }, { dishName: 'Rice', quantity: '1/2 bowl' }]
      : [{ dishName: 'Rice', quantity: '1 bowl' }, { dishName: 'Chicken Curry', quantity: '2 pieces' }, { dishName: 'Salad', quantity: '1 bowl' }];
  } else {
    lunch = [{ dishName: 'Rice', quantity: '1 bowl' }, { dishName: 'Dal', quantity: '1 bowl' }, { dishName: 'Egg Curry', quantity: '1 piece' }];
  }
  
  // Dinner options
  if (regionalCuisine.includes('South Indian')) {
    dinner = isSoftDiet
      ? [{ dishName: 'Rice Porridge', quantity: '1 bowl' }, { dishName: 'Rasam', quantity: '1 bowl' }]
      : [{ dishName: 'Rice', quantity: '1 bowl' }, { dishName: 'Sambar', quantity: '1 bowl' }, { dishName: 'Vegetable Curry', quantity: '1 bowl' }];
  } else {
    dinner = isSoftDiet
      ? [{ dishName: 'Khichdi', quantity: '1 bowl' }, { dishName: 'Yogurt', quantity: '1 bowl' }]
      : [{ dishName: 'Roti', quantity: '2 pieces' }, { dishName: 'Dal', quantity: '1 bowl' }, { dishName: 'Vegetable', quantity: '1 bowl' }];
  }
  
  // Snacks (if 5 meals)
  if (mealFrequency === '5 Small Meals') {
    snack = isLowAppetite
      ? [{ dishName: 'Nuts', quantity: '10 pieces' }, { dishName: 'Fruits', quantity: '1 piece' }]
      : [{ dishName: 'Tea', quantity: '1 cup' }, { dishName: 'Biscuits', quantity: '2 pieces' }];
  }
  
  return { breakfast, lunch, dinner, snack };
};

// Create a new diet
exports.createDiet = async (req, res) => {
  console.log('[ENDPOINT] POST /api/diets - Create Diet');
  try {
    const { firebaseUid, preferences } = req.body;
    
    if (!firebaseUid || !preferences) {
      return res.status(400).json({
        success: false,
        message: 'firebaseUid and preferences are required'
      });
    }
    
    // Find user
    const user = await User.findOne({ firebaseUid });
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }
    
    // Generate dummy diet
    const { breakfast, lunch, dinner, snack } = generateDummyDiet(preferences);
    
    // Create diet
    const diet = new Diet({
      user: user._id,
      breakfast,
      lunch,
      dinner,
      snack,
      preferences
    });
    
    await diet.save();
    await diet.populate('user', 'email firebaseUid');
    
    console.log(`[ENDPOINT] Diet created for user: ${user.email}`);
    return res.status(201).json({
      success: true,
      message: 'Diet created successfully',
      diet
    });
  } catch (error) {
    console.error('Error creating diet:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Get all diets for a user
exports.getUserDiets = async (req, res) => {
  console.log('[ENDPOINT] GET /api/diets/user/:firebaseUid - Get User Diets');
  try {
    const { firebaseUid } = req.params;
    
    if (!firebaseUid) {
      return res.status(400).json({
        success: false,
        message: 'firebaseUid is required'
      });
    }
    
    // Find user
    const user = await User.findOne({ firebaseUid });
    if (!user) {
      return res.status(404).json({
        success: false,
        message: 'User not found'
      });
    }
    
    // Get all diets for user
    const diets = await Diet.find({ user: user._id })
      .populate('user', 'email firebaseUid')
      .sort({ createdAt: -1 });
    
    console.log(`[ENDPOINT] Retrieved ${diets.length} diets for user: ${user.email}`);
    return res.status(200).json({
      success: true,
      count: diets.length,
      diets
    });
  } catch (error) {
    console.error('Error getting user diets:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Get a single diet by ID
exports.getDietById = async (req, res) => {
  console.log('[ENDPOINT] GET /api/diets/:id - Get Diet by ID');
  try {
    const { id } = req.params;
    
    const diet = await Diet.findById(id).populate('user', 'email firebaseUid');
    
    if (!diet) {
      return res.status(404).json({
        success: false,
        message: 'Diet not found'
      });
    }
    
    return res.status(200).json({
      success: true,
      diet
    });
  } catch (error) {
    console.error('Error getting diet:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Update a diet
exports.updateDiet = async (req, res) => {
  console.log('[ENDPOINT] PUT /api/diets/:id - Update Diet');
  try {
    const { id } = req.params;
    const { breakfast, lunch, dinner, snack, preferences } = req.body;
    
    const diet = await Diet.findById(id);
    
    if (!diet) {
      return res.status(404).json({
        success: false,
        message: 'Diet not found'
      });
    }
    
    // Update fields
    if (breakfast !== undefined) diet.breakfast = breakfast;
    if (lunch !== undefined) diet.lunch = lunch;
    if (dinner !== undefined) diet.dinner = dinner;
    if (snack !== undefined) diet.snack = snack;
    if (preferences !== undefined) diet.preferences = preferences;
    
    await diet.save();
    await diet.populate('user', 'email firebaseUid');
    
    console.log(`[ENDPOINT] Diet updated: ${id}`);
    return res.status(200).json({
      success: true,
      message: 'Diet updated successfully',
      diet
    });
  } catch (error) {
    console.error('Error updating diet:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

// Delete a diet
exports.deleteDiet = async (req, res) => {
  console.log('[ENDPOINT] DELETE /api/diets/:id - Delete Diet');
  try {
    const { id } = req.params;
    
    const diet = await Diet.findByIdAndDelete(id);
    
    if (!diet) {
      return res.status(404).json({
        success: false,
        message: 'Diet not found'
      });
    }
    
    console.log(`[ENDPOINT] Diet deleted: ${id}`);
    return res.status(200).json({
      success: true,
      message: 'Diet deleted successfully'
    });
  } catch (error) {
    console.error('Error deleting diet:', error);
    return res.status(500).json({
      success: false,
      message: 'Server error',
      error: error.message
    });
  }
};

