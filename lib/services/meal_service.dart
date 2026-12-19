import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import '../models/category.dart';
import '../models/meal.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

class MealService {
  static const _base = 'https://www.themealdb.com/api/json/v1/1';

  Future<Map<String, dynamic>> _get(String path) async {
    try {
      final res = await http
          .get(Uri.parse('$_base/$path'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw ApiException('Server error (${res.statusCode})');
      }
      return jsonDecode(res.body) as Map<String, dynamic>;
    } on SocketException {
      throw ApiException('No internet connection');
    } on http.ClientException {
      throw ApiException('No internet connection');
    } on TimeoutException {
      throw ApiException('Request timed out');
    } on FormatException {
      throw ApiException('Bad response from server');
    }
  }

  List<Meal> _meals(Map<String, dynamic> d) =>
      ((d['meals'] ?? []) as List)
          .map((e) => Meal.fromJson(e as Map<String, dynamic>))
          .toList();

  Future<List<Meal>> search(String q) async =>
      _meals(await _get('search.php?s=${Uri.encodeQueryComponent(q)}'));

  Future<List<Meal>> byCategory(String c) async =>
      _meals(await _get('filter.php?c=${Uri.encodeQueryComponent(c)}'));

  Future<Meal> lookup(String id) async {
    final list = _meals(await _get('lookup.php?i=$id'));
    if (list.isEmpty) throw ApiException('Meal not found');
    return list.first;
  }

  Future<Meal> random() async {
    final list = _meals(await _get('random.php'));
    if (list.isEmpty) throw ApiException('No meal returned');
    return list.first;
  }

  Future<List<Category>> categories() async {
    final d = await _get('categories.php');
    return ((d['categories'] ?? []) as List)
        .map((e) => Category.fromJson(e as Map<String, dynamic>))
        .toList();
  }
}
