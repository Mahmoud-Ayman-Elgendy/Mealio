import 'package:flutter/foundation.dart' hide Category;
import '../models/category.dart';
import '../models/meal.dart';
import '../services/meal_service.dart';

enum LoadStatus { loading, success, empty, error }

class MealProvider extends ChangeNotifier {
  final _service = MealService();

  LoadStatus status = LoadStatus.loading;
  String error = '';
  List<Meal> meals = [];
  List<Category> categories = [];
  String? selected;
  Future<List<Meal>> Function()? _last;

  MealProvider() {
    search('chicken');
  }

  Future<void> search(String q) {
    selected = null;
    return _run(() => _service.search(q));
  }

  Future<void> selectCategory(String c) {
    selected = c;
    return _run(() => _service.byCategory(c));
  }

  /// Re-runs the last request (Retry button)
  Future<void> retry() => _last == null ? Future.value() : _run(_last!);

  Future<void> _run(Future<List<Meal>> Function() action) async {
    _last = action;
    status = LoadStatus.loading;
    notifyListeners();
    try {
      if (categories.isEmpty) {
        try {
          categories = await _service.categories();
        } catch (_) {}
      }
      meals = await action();
      status = meals.isEmpty ? LoadStatus.empty : LoadStatus.success;
    } on ApiException catch (e) {
      error = e.message;
      status = LoadStatus.error;
    } catch (_) {
      error = 'Something went wrong';
      status = LoadStatus.error;
    }
    notifyListeners();
  }
}
