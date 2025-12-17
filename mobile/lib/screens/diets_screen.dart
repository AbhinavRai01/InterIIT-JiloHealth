import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:easy_localization/easy_localization.dart';
import '../services/auth_service.dart';
import '../services/api_service.dart';
import '../utils/dish_translator.dart';
import 'diet_form_screen.dart';

class DietsScreen extends StatefulWidget {
  const DietsScreen({super.key});

  @override
  State<DietsScreen> createState() => _DietsScreenState();
}

class _DietsScreenState extends State<DietsScreen> {
  List<Map<String, dynamic>> _diets = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDiets();
  }

  Future<void> _loadDiets() async {
    setState(() => _isLoading = true);
    final authService = Provider.of<AuthService>(context, listen: false);
    final user = authService.currentUser;
    
    if (user != null) {
      final diets = await ApiService.getUserDiets(firebaseUid: user.uid);
      setState(() {
        _diets = diets;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _deleteDiet(String dietId) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete'.tr()),
        content: const Text('Are you sure you want to delete this diet?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('delete'.tr()),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final success = await ApiService.deleteDiet(dietId: dietId);
      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('diet_deleted'.tr())),
        );
        _loadDiets();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('diet_delete_failed'.tr())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('my_diets'.tr()),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _diets.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.restaurant_menu,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'no_diets'.tr(),
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.grey[600],
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadDiets,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _diets.length,
                    itemBuilder: (context, index) {
                      final diet = _diets[index];
                      return _buildDietCard(diet);
                    },
                  ),
                ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const DietFormScreen(),
            ),
          );
          if (result == true) {
            _loadDiets();
          }
        },
        icon: const Icon(Icons.add),
        label: Text('create_new_diet'.tr()),
      ),
    );
  }

  Widget _buildDietCard(Map<String, dynamic> diet) {
    final createdAt = diet['createdAt'] != null
        ? DateTime.parse(diet['createdAt'])
        : DateTime.now();
    
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${'created_on'.tr()} ${_formatDate(createdAt)}',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (diet['preferences'] != null)
                        Text(
                          '${diet['preferences']['foodPreference']} • ${diet['preferences']['regionalCuisine']}',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  color: Colors.red,
                  onPressed: () => _deleteDiet(diet['_id']),
                ),
              ],
            ),
            const Divider(height: 24),
            if (diet['breakfast'] != null && (diet['breakfast'] as List).isNotEmpty)
              _buildMealSection('breakfast'.tr(), diet['breakfast']),
            if (diet['lunch'] != null && (diet['lunch'] as List).isNotEmpty)
              _buildMealSection('lunch'.tr(), diet['lunch']),
            if (diet['dinner'] != null && (diet['dinner'] as List).isNotEmpty)
              _buildMealSection('dinner'.tr(), diet['dinner']),
            if (diet['snack'] != null && (diet['snack'] as List).isNotEmpty)
              _buildMealSection('snack'.tr(), diet['snack']),
          ],
        ),
      ),
    );
  }

  Widget _buildMealSection(String title, List dishes) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          ...dishes.map<Widget>((dish) {
            return Padding(
              padding: const EdgeInsets.only(left: 8, bottom: 4),
              child: Row(
                children: [
                  const Text('• ', style: TextStyle(fontSize: 16)),
                  Expanded(
                  child: Text(
                    '${DishTranslator.translateDishName(dish['dishName'])} - ${dish['quantity']}',
                    style: const TextStyle(fontSize: 14),
                  ),
                  ),
                ],
              ),
            );
          }),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}

