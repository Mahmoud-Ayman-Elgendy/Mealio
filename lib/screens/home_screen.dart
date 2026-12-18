import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/meals_provider.dart';
import '../widgets/meal_tile.dart';
import 'favorites_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.watch<MealsProvider>();

    Widget body;
    if (p.loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (p.error != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(p.error!),
            ElevatedButton(onPressed: p.retry, child: const Text('Retry')),
          ],
        ),
      );
    } else if (!p.searched) {
      body = const Center(child: Text('Search for a recipe, e.g. chicken'));
    } else if (p.meals.isEmpty) {
      body = const Center(child: Text('No recipes found'));
    } else {
      body = ListView.builder(
        itemCount: p.meals.length,
        itemBuilder: (_, i) => MealTile(meal: p.meals[i]),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recipes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.favorite),
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const FavoritesScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => FirebaseAuth.instance.signOut(),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              onSubmitted: p.search,
              decoration: const InputDecoration(
                hintText: 'Search a meal...',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
            ),
          ),
          Expanded(child: body),
        ],
      ),
    );
  }
}
