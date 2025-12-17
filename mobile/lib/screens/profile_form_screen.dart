import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/auth_service.dart';
import '../services/user_service.dart';
import '../main.dart';

class ProfileFormScreen extends StatefulWidget {
  const ProfileFormScreen({super.key});

  @override
  State<ProfileFormScreen> createState() => _ProfileFormScreenState();
}

class _ProfileFormScreenState extends State<ProfileFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _dobController = TextEditingController();
  final _ageController = TextEditingController();
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  
  String? _selectedSex;
  DateTime? _selectedDate;
  
  final Map<String, bool> _medicalConditions = {
    'diabetes': false,
    'hypertension': false,
    'arthritis': false,
    'copd': false,
    'heartDisease': false,
    'none': false,
  };

  @override
  void dispose() {
    _fullNameController.dispose();
    _dobController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 365 * 25)),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: Color(0xFF2962FF),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
        _dobController.text = DateFormat('MM / dd / yyyy').format(picked);
        // Calculate age
        final now = DateTime.now();
        final calculatedAge = now.year - picked.year;
        final age = (now.month < picked.month || (now.month == picked.month && now.day < picked.day))
            ? calculatedAge - 1
            : calculatedAge;
        _ageController.text = age.toString();
      });
    }
  }

  Future<void> _handleContinue() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_selectedSex == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select your gender identity')),
      );
      return;
    }

    // Handle medical conditions
    if (_medicalConditions['none'] == true) {
      _medicalConditions['diabetes'] = false;
      _medicalConditions['hypertension'] = false;
      _medicalConditions['arthritis'] = false;
      _medicalConditions['copd'] = false;
      _medicalConditions['heartDisease'] = false;
    } else {
      if (_medicalConditions['diabetes'] == true ||
          _medicalConditions['hypertension'] == true ||
          _medicalConditions['arthritis'] == true ||
          _medicalConditions['copd'] == true ||
          _medicalConditions['heartDisease'] == true) {
        _medicalConditions['none'] = false;
      }
    }

    final authService = Provider.of<AuthService>(context, listen: false);
    final userService = Provider.of<UserService>(context, listen: false);
    final user = authService.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('user_not_authenticated'.tr())),
      );
      return;
    }

    final success = await userService.updateProfile(
      firebaseUid: user.uid,
      age: int.tryParse(_ageController.text),
      weight: double.tryParse(_weightController.text),
      height: double.tryParse(_heightController.text),
      biologicalSex: _selectedSex,
      medicalConditions: _medicalConditions,
    );

    if (mounted) {
      if (success) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const AuthWrapper()),
          (route) => false,
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('profile_save_failed'.tr())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Top Bar
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF5F7FA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.arrow_back,
                      color: Colors.black87,
                    ),
                  ),
                  const Text(
                    'Create Profile',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: Color(0xFF1A1A1A),
                    ),
                  ),
                  const SizedBox(width: 40),
                ],
              ),
            ),
            
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Progress Indicator
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 32,
                            height: 8,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFC107),
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.grey[300],
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      const Text(
                        'Let\'s get to know you',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1A1A1A),
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your health journey starts with the basics. This helps us personalize your QuickCheck experience.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),
                      
                      // Profile Picture Placeholder
                      Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF5F7FA),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.person,
                              size: 50,
                              color: Colors.grey[400],
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: const BoxDecoration(
                                color: Color(0xFFFFC107),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Full Name Field
                      _buildTextField(
                        label: 'Full Name',
                        controller: _fullNameController,
                        hint: 'e.g. Jane Doe',
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Please enter your full name';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      // Date of Birth Field
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Date of Birth',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 8),
                          TextFormField(
                            controller: _dobController,
                            readOnly: true,
                            onTap: () => _selectDate(context),
                            decoration: InputDecoration(
                              hintText: 'MM / DD / YYYY',
                              hintStyle: TextStyle(color: Colors.grey[400]),
                              suffixIcon: const Icon(Icons.calendar_today, size: 20),
                              filled: true,
                              fillColor: const Color(0xFFF5F7FA),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              focusedBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: const BorderSide(color: Color(0xFF2962FF), width: 2),
                              ),
                              contentPadding: const EdgeInsets.all(16),
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select your date of birth';
                              }
                              return null;
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      
                      // Age Field (auto-filled from DOB)
                      _buildTextField(
                        label: 'age'.tr(),
                        controller: _ageController,
                        hint: 'age'.tr(),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'enter_age'.tr();
                          }
                          final age = int.tryParse(value);
                          if (age == null || age < 1 || age > 150) {
                            return 'enter_valid_age'.tr();
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      // Weight Field
                      _buildTextField(
                        label: 'weight'.tr(),
                        controller: _weightController,
                        hint: 'weight'.tr(),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'enter_weight'.tr();
                          }
                          final weight = double.tryParse(value);
                          if (weight == null || weight < 1 || weight > 1000) {
                            return 'enter_valid_weight'.tr();
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      // Height Field
                      _buildTextField(
                        label: 'height'.tr(),
                        controller: _heightController,
                        hint: 'height'.tr(),
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'enter_height'.tr();
                          }
                          final height = double.tryParse(value);
                          if (height == null || height < 1 || height > 300) {
                            return 'enter_valid_height'.tr();
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      
                      // Gender Identity
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Gender Identity',
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildGenderButton('Female', 'female'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildGenderButton('Male', 'male'),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: _buildGenderButton('Non-binary', 'other'),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _buildGenderButton('Other', 'other'),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Medical Conditions
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'medical_conditions'.tr(),
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey[800],
                            ),
                          ),
                          const SizedBox(height: 12),
                          ..._medicalConditions.keys.map((condition) {
                            return CheckboxListTile(
                              title: Text(_getConditionLabel(condition)),
                              value: _medicalConditions[condition],
                              onChanged: (bool? value) {
                                setState(() {
                                  if (condition == 'none') {
                                    if (value == true) {
                                      _medicalConditions['diabetes'] = false;
                                      _medicalConditions['hypertension'] = false;
                                      _medicalConditions['arthritis'] = false;
                                      _medicalConditions['copd'] = false;
                                      _medicalConditions['heartDisease'] = false;
                                      _medicalConditions['none'] = true;
                                    } else {
                                      _medicalConditions['none'] = false;
                                    }
                                  } else {
                                    _medicalConditions[condition] = value ?? false;
                                    if (value == true) {
                                      _medicalConditions['none'] = false;
                                    }
                                  }
                                });
                              },
                              contentPadding: EdgeInsets.zero,
                              activeColor: const Color(0xFF2962FF),
                            );
                          }).toList(),
                        ],
                      ),
                      const SizedBox(height: 32),
                      
                      // Continue Button
                      Consumer<UserService>(
                        builder: (context, userService, _) {
                          return ElevatedButton(
                            onPressed: userService.isLoading ? null : _handleContinue,
                            style: ElevatedButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              backgroundColor: const Color(0xFF2962FF),
                              foregroundColor: Colors.white,
                              elevation: 0,
                              minimumSize: const Size(double.infinity, 56),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: userService.isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                    ),
                                  )
                                : Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: const [
                                      Text(
                                        'Continue',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 8),
                                      Icon(Icons.arrow_forward, size: 20),
                                    ],
                                  ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      
                      // Why we ask link
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.lock_outline, size: 14, color: Colors.grey[500]),
                          const SizedBox(width: 6),
                          Text(
                            'Why we ask for this?',
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required String label,
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            color: Colors.grey[800],
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: TextStyle(color: Colors.grey[400]),
            filled: true,
            fillColor: const Color(0xFFF5F7FA),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFF2962FF), width: 2),
            ),
            contentPadding: const EdgeInsets.all(16),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildGenderButton(String label, String value) {
    final isSelected = _selectedSex == value;
    return InkWell(
      onTap: () {
        setState(() {
          _selectedSex = value;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF2962FF).withOpacity(0.1) : const Color(0xFFF5F7FA),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? const Color(0xFF2962FF) : Colors.transparent,
            width: 2,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            color: isSelected ? const Color(0xFF2962FF) : Colors.grey[700],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }

  String _getConditionLabel(String condition) {
    switch (condition) {
      case 'diabetes':
        return 'diabetes'.tr();
      case 'hypertension':
        return 'hypertension'.tr();
      case 'arthritis':
        return 'arthritis'.tr();
      case 'copd':
        return 'copd'.tr();
      case 'heartDisease':
        return 'heart_disease'.tr();
      case 'none':
        return 'none'.tr();
      default:
        return condition;
    }
  }
}
