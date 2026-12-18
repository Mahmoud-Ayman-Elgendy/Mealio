import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../models/meal.dart';

// Talks to the live TheMealDB API.
class MealService {
  Future<List<Meal>> search(String query) async {
    final url = Uri.parse(
        'https://www.themealdb.com/api/json/v1/1/search.php?s=${Uri.encodeComponent(query)}');
    try {
      final res = await http.get(url).timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) {
        throw Exception('Server error (${res.statusCode})');
      }
      // when nothing is found the API sends {"meals": null}
      final list = jsonDecode(res.body)['meals'] as List?;
      return (list ?? []).map((m) => Meal.fromJson(m)).toList();
    } on TimeoutException {
      throw Exception('Request timed out');
    } on SocketException {
      throw Exception('No internet connection');
    } on http.ClientException {
      throw Exception('No internet connection');
    }
  }
}
