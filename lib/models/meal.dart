// One recipe. The same keys are used for the API and for Firestore.
class Meal {
  final String id;
  final String name;
  final String category;
  final String thumb;
  final String instructions;

  Meal({
    required this.id,
    required this.name,
    required this.category,
    required this.thumb,
    required this.instructions,
  });

  factory Meal.fromJson(Map<String, dynamic> json) => Meal(
        id: json['idMeal'] ?? '',
        name: json['strMeal'] ?? '',
        category: json['strCategory'] ?? '',
        thumb: json['strMealThumb'] ?? '',
        instructions: json['strInstructions'] ?? '',
      );

  Map<String, dynamic> toJson() => {
        'idMeal': id,
        'strMeal': name,
        'strCategory': category,
        'strMealThumb': thumb,
        'strInstructions': instructions,
      };
}
