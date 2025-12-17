import 'package:easy_localization/easy_localization.dart';

class DishTranslator {
  // Map English dish names to translation keys
  static final Map<String, String> _dishNameMap = {
    'Soft Idli': 'soft_idli',
    'Sambar': 'sambar',
    'Dosa': 'dosa',
    'Coconut Chutney': 'coconut_chutney',
    'Dalia': 'dalia',
    'Boiled Egg': 'boiled_egg',
    'Paratha': 'paratha',
    'Curd': 'curd',
    'Oatmeal': 'oatmeal',
    'Banana': 'banana',
    'Toast': 'toast',
    'Butter': 'butter',
    'Dal Khichdi': 'dal_khichdi',
    'Raita': 'raita',
    'Rice': 'rice',
    'Dal': 'dal',
    'Vegetable Curry': 'vegetable_curry',
    'Chicken Soup': 'chicken_soup',
    'Chicken Curry': 'chicken_curry',
    'Salad': 'salad',
    'Egg Curry': 'egg_curry',
    'Rice Porridge': 'rice_porridge',
    'Rasam': 'rasam',
    'Khichdi': 'khichdi',
    'Yogurt': 'yogurt',
    'Roti': 'roti',
    'Vegetable': 'vegetable',
    'Nuts': 'nuts',
    'Fruits': 'fruits',
    'Tea': 'tea',
    'Biscuits': 'biscuits',
  };

  /// Translate a dish name to the current locale
  static String translateDishName(String dishName) {
    final translationKey = _dishNameMap[dishName];
    if (translationKey != null) {
      return translationKey.tr();
    }
    // If no translation found, return original name
    return dishName;
  }
}

