import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/meal_service.dart';

// Holds the search state: loading / error / empty / results.
class MealsProvider extends ChangeNotifier {
  final _service = MealService();

  List<Meal> meals = [];
  bool loading = false;
  bool searched = false;
  String? error;
  String _last = '';

  Future<void> search(String query) async {
    query = query.trim();
    if (query.isEmpty) return;
    _last = query;
    loading = true;
    searched = true;
    error = null;
    notifyListeners();
    try {
      meals = await _service.search(query);
    } catch (e) {
      meals = [];
      error = e.toString().replaceFirst('Exception: ', '');
    }
    loading = false;
    notifyListeners();
  }

  void retry() => search(_last);
}
