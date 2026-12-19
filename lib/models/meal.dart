class Meal {
  final String id;
  final String name;
  final String thumb;
  final String? category;
  final String? area;
  final String? instructions;
  final List<String> ingredients;

  Meal({
    required this.id,
    required this.name,
    required this.thumb,
    this.category,
    this.area,
    this.instructions,
    this.ingredients = const [],
  });

  // From TheMealDB API
  factory Meal.fromJson(Map<String, dynamic> j) {
    final ing = <String>[];
    for (var i = 1; i <= 20; i++) {
      final n = (j['strIngredient$i'] ?? '').toString().trim();
      final m = (j['strMeasure$i'] ?? '').toString().trim();
      if (n.isNotEmpty) ing.add(m.isEmpty ? n : '$m $n');
    }
    return Meal(
      id: (j['idMeal'] ?? '').toString(),
      name: (j['strMeal'] ?? '').toString(),
      thumb: (j['strMealThumb'] ?? '').toString(),
      category: j['strCategory']?.toString(),
      area: j['strArea']?.toString(),
      instructions: j['strInstructions']?.toString(),
      ingredients: ing,
    );
  }

  // From Firestore (favorites)
  factory Meal.fromMap(Map<String, dynamic> m) => Meal(
    id: (m['id'] ?? '').toString(),
    name: (m['name'] ?? '').toString(),
    thumb: (m['thumb'] ?? '').toString(),
    category: m['category']?.toString(),
    area: m['area']?.toString(),
    instructions: m['instructions']?.toString(),
    ingredients: ((m['ingredients'] ?? []) as List)
        .map((e) => e.toString())
        .toList(),
  );

  /// True when the full details are already stored (no API call needed).
  bool get hasDetails =>
      (instructions ?? '').isNotEmpty && ingredients.isNotEmpty;

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'thumb': thumb,
    'category': category,
    'area': area,
    'instructions': instructions,
    'ingredients': ingredients,
  };
}
