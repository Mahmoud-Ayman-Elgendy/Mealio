import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/meal.dart';
import '../services/fav_service.dart';

// One recipe row. The heart is live: it follows Firestore.
class MealTile extends StatelessWidget {
  final Meal meal;
  const MealTile({super.key, required this.meal});

  @override
  Widget build(BuildContext context) {
    final fav = FavService();
    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: fav.one(meal.id),
      builder: (context, snap) {
        final saved = snap.data?.exists ?? false;
        return ListTile(
          leading: Image.network(
            meal.thumb,
            width: 56,
            height: 56,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => const Icon(Icons.restaurant),
          ),
          title: Text(meal.name),
          subtitle: Text(meal.category),
          trailing: IconButton(
            // the only animation: the heart fades between empty and full
            icon: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              child: Icon(
                saved ? Icons.favorite : Icons.favorite_border,
                key: ValueKey(saved),
                color: Colors.red,
              ),
            ),
            onPressed: () => saved ? fav.remove(meal.id) : fav.add(meal),
          ),
          onTap: () => showDialog(
            context: context,
            builder: (_) => AlertDialog(
              title: Text(meal.name),
              content: SingleChildScrollView(child: Text(meal.instructions)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
