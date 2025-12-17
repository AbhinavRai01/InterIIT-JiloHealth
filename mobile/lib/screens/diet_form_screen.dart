import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';

class DietFormScreen extends StatefulWidget {
  const DietFormScreen({super.key});

  @override
  State<DietFormScreen> createState() => _DietFormScreenState();
}

class _DietFormScreenState extends State<DietFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();
  
  // Form fields
  String? _foodPreference;
  String? _regionalCuisine;
  String? _spiceTolerance;
  String? _chewingDifficulty;
  String? _appetiteIssues;
  String? _cookingPerson;
  String? _mealFrequency;
  final _foodAllergiesController = TextEditingController();
  final _dislikedIngredientsController = TextEditingController();
  
  bool _isSubmitting = false;

  @override
  void dispose() {
    _foodAllergiesController.dispose();
    _dislikedIngredientsController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _submitForm() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isSubmitting = true);

    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('user_not_authenticated'.tr())),
      );
      setState(() => _isSubmitting = false);
      return;
    }

    final preferences = {
      'foodPreference': _foodPreference!,
      'regionalCuisine': _regionalCuisine!,
      'spiceTolerance': _spiceTolerance!,
      'chewingDifficulty': _chewingDifficulty!,
      'appetiteIssues': _appetiteIssues!,
      'cookingPerson': _cookingPerson!,
      'mealFrequency': _mealFrequency!,
      'foodAllergies': _foodAllergiesController.text.trim(),
      'dislikedIngredients': _dislikedIngredientsController.text.trim(),
    };

    final diet = await ApiService.createDiet(
      firebaseUid: user.uid,
      preferences: preferences,
    );

    setState(() => _isSubmitting = false);

    if (diet != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('diet_created'.tr())),
      );
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('diet_create_failed'.tr())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('create_new_diet'.tr()),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          children: [
            // Section 1: Taste & Culture
            _buildSectionHeader('Taste & Culture Preferences'),
            const SizedBox(height: 16),
            
            // Food Preference
            DropdownButtonFormField<String>(
              value: _foodPreference,
              decoration: InputDecoration(
                labelText: 'food_preference'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'Vegetarian', child: Text('vegetarian'.tr())),
                DropdownMenuItem(value: 'Eggetarian', child: Text('eggetarian'.tr())),
                DropdownMenuItem(value: 'Non-Vegetarian', child: Text('non_vegetarian'.tr())),
                DropdownMenuItem(value: 'Vegan', child: Text('vegan'.tr())),
              ],
              onChanged: (value) => setState(() => _foodPreference = value),
              validator: (value) => value == null ? 'Please select food preference' : null,
            ),
            const SizedBox(height: 16),
            
            // Regional Cuisine
            DropdownButtonFormField<String>(
              value: _regionalCuisine,
              decoration: InputDecoration(
                labelText: 'regional_cuisine'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'North Indian (Roti/Dal focus)', child: Text('north_indian'.tr())),
                DropdownMenuItem(value: 'South Indian (Rice/Idli focus)', child: Text('south_indian'.tr())),
                DropdownMenuItem(value: 'Continental/Bland', child: Text('continental'.tr())),
                DropdownMenuItem(value: 'Bengali', child: Text('bengali'.tr())),
                DropdownMenuItem(value: 'Maharashtrian', child: Text('maharashtrian'.tr())),
              ],
              onChanged: (value) => setState(() => _regionalCuisine = value),
              validator: (value) => value == null ? 'Please select regional cuisine' : null,
            ),
            const SizedBox(height: 16),
            
            // Spice Tolerance
            DropdownButtonFormField<String>(
              value: _spiceTolerance,
              decoration: InputDecoration(
                labelText: 'spice_tolerance'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'Low', child: Text('low'.tr())),
                DropdownMenuItem(value: 'Medium', child: Text('medium'.tr())),
                DropdownMenuItem(value: 'High', child: Text('high'.tr())),
              ],
              onChanged: (value) => setState(() => _spiceTolerance = value),
              validator: (value) => value == null ? 'Please select spice tolerance' : null,
            ),
            const SizedBox(height: 24),
            
            // Section 2: Senior-Specific Constraints
            _buildSectionHeader('Senior-Specific Constraints'),
            const SizedBox(height: 16),
            
            // Chewing Difficulty
            DropdownButtonFormField<String>(
              value: _chewingDifficulty,
              decoration: InputDecoration(
                labelText: 'chewing_difficulty'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'Yes', child: Text('yes'.tr())),
                DropdownMenuItem(value: 'No', child: Text('no'.tr())),
              ],
              onChanged: (value) => setState(() => _chewingDifficulty = value),
              validator: (value) => value == null ? 'Please select chewing difficulty' : null,
            ),
            const SizedBox(height: 16),
            
            // Appetite Issues
            DropdownButtonFormField<String>(
              value: _appetiteIssues,
              decoration: InputDecoration(
                labelText: 'appetite_issues'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'Normal Appetite', child: Text('normal_appetite'.tr())),
                DropdownMenuItem(value: 'Low Appetite', child: Text('low_appetite'.tr())),
                DropdownMenuItem(value: 'High Appetite', child: Text('high_appetite'.tr())),
              ],
              onChanged: (value) => setState(() => _appetiteIssues = value),
              validator: (value) => value == null ? 'Please select appetite issues' : null,
            ),
            const SizedBox(height: 24),
            
            // Section 3: Logistics
            _buildSectionHeader('Logistics'),
            const SizedBox(height: 16),
            
            // Cooking Person
            DropdownButtonFormField<String>(
              value: _cookingPerson,
              decoration: InputDecoration(
                labelText: 'cooking_person'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: 'Self', child: Text('self'.tr())),
                DropdownMenuItem(value: 'Caregiver/Family', child: Text('caregiver'.tr())),
                DropdownMenuItem(value: 'Professional Cook', child: Text('professional_cook'.tr())),
              ],
              onChanged: (value) => setState(() => _cookingPerson = value),
              validator: (value) => value == null ? 'Please select cooking person' : null,
            ),
            const SizedBox(height: 16),
            
            // Meal Frequency
            DropdownButtonFormField<String>(
              value: _mealFrequency,
              decoration: InputDecoration(
                labelText: 'meal_frequency'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              items: [
                DropdownMenuItem(value: '3 Main Meals', child: Text('three_meals'.tr())),
                DropdownMenuItem(value: '5 Small Meals', child: Text('five_meals'.tr())),
              ],
              onChanged: (value) => setState(() => _mealFrequency = value),
              validator: (value) => value == null ? 'Please select meal frequency' : null,
            ),
            const SizedBox(height: 24),
            
            // Section 4: Exclusions
            _buildSectionHeader('Exclusions'),
            const SizedBox(height: 16),
            
            // Food Allergies
            TextFormField(
              controller: _foodAllergiesController,
              decoration: InputDecoration(
                labelText: 'food_allergies'.tr(),
                hintText: 'food_allergies_hint'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 16),
            
            // Disliked Ingredients
            TextFormField(
              controller: _dislikedIngredientsController,
              decoration: InputDecoration(
                labelText: 'disliked_ingredients'.tr(),
                hintText: 'disliked_ingredients_hint'.tr(),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 32),
            
            // Submit Button
            ElevatedButton(
              onPressed: _isSubmitting ? null : _submitForm,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isSubmitting
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Text(
                      'create_diet'.tr(),
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
  }
}

